require('dotenv').config();
const prisma = require('../src/config/prisma');
const { getSiteSummary } = require('../src/services/site.service');
const { parseDateOnly } = require('../src/utils/dates');

const TARGET_CLIENT_NAME = 'Ashish Mane';
const END_DATE_STR = '2026-12-23';

const WORKERS_TO_ADD = [
  { name: 'Mama', role: 'Labour', dailyWageRupees: 0, startDate: '2026-12-14' },
  { name: 'Begari', role: 'Helper', dailyWageRupees: 900, startDate: '2026-12-18' },
  { name: 'Ram Mistari', role: 'Mason', dailyWageRupees: 1200, startDate: '2026-12-21' },
  { name: 'Chinu', role: 'Labour', dailyWageRupees: 1200, startDate: '2026-12-23' },
  { name: 'Ankit', role: 'Labour', dailyWageRupees: 900, startDate: '2026-12-23' },
];

const EXPENSES_TO_ADD = [
  // 21 Dec 2026 (Expected: ₹19,490)
  { date: '2026-12-21', itemName: 'Bricks (500 pcs)', amountRupees: 5000, category: 'Material' },
  { date: '2026-12-21', itemName: 'Reti / sand (1.5 tempo)', amountRupees: 2850, category: 'Material' },
  { date: '2026-12-21', itemName: 'Cement (2 bags)', amountRupees: 640, category: 'Material' },
  { date: '2026-12-21', itemName: 'Municipality', amountRupees: 10000, category: 'Permit / Government' },
  { date: '2026-12-21', itemName: 'Toilet tank', amountRupees: 1000, category: 'Material' },
  // 22 Dec 2026 (Expected: ₹3,500)
  { date: '2026-12-22', itemName: 'Cement (5 bags)', amountRupees: 1600, category: 'Material' },
  { date: '2026-12-22', itemName: 'Reti / sand (1 tempo)', amountRupees: 1900, category: 'Material' },
  // 23 Dec 2026 (Expected: ₹13,500)
  { date: '2026-12-23', itemName: 'Cement (5 bags)', amountRupees: 1600, category: 'Material' },
  { date: '2026-12-23', itemName: 'Bricks (1000 pcs)', amountRupees: 10000, category: 'Material' },
  { date: '2026-12-23', itemName: 'Reti / sand (1 tempo)', amountRupees: 1900, category: 'Material' },
];

function formatInr(paise) {
  return new Intl.NumberFormat('en-IN', {
    style: 'currency',
    currency: 'INR',
    maximumFractionDigits: paise % 100 === 0 ? 0 : 2,
  }).format(paise / 100);
}

function getDateRangeInclusive(startStr, endStr) {
  const dates = [];
  let current = parseDateOnly(startStr);
  const end = parseDateOnly(endStr);
  while (current <= end) {
    dates.push(new Date(current.getTime()));
    current = new Date(current.getTime() + 24 * 60 * 60 * 1000);
  }
  return dates;
}

async function main() {
  // 1. Find existing site (do not create or modify it)
  const matchingSites = await prisma.site.findMany({
    where: {
      clientName: { equals: TARGET_CLIENT_NAME, mode: 'insensitive' },
    },
    orderBy: { id: 'asc' },
  });

  if (matchingSites.length === 0) {
    console.error(
      `Error: No site found with clientName "${TARGET_CLIENT_NAME}" (case-insensitive).`
    );
    process.exit(1);
  }

  if (matchingSites.length > 1) {
    console.error(
      `Error: Multiple sites matched "${TARGET_CLIENT_NAME}". Please keep only one or specify which ID to use:`
    );
    for (const s of matchingSites) {
      console.error(
        `  - ID ${s.id}: ${s.clientName} | ${s.address} | ${s.status}`
      );
    }
    process.exit(1);
  }

  const site = matchingSites[0];
  console.log(`\nSite found: ID ${site.id} — "${site.clientName}" (${site.address})`);

  // 2. Workers & Attendance
  let workersAdded = 0;
  let workersReused = 0;
  const attendanceReport = [];

  for (const spec of WORKERS_TO_ADD) {
    const desiredWagePaise = BigInt(spec.dailyWageRupees) * 100n;
    let worker = await prisma.worker.findFirst({
      where: {
        name: { equals: spec.name, mode: 'insensitive' },
      },
      orderBy: { id: 'asc' },
    });

    if (!worker) {
      worker = await prisma.worker.create({
        data: {
          name: spec.name,
          phone: '',
          role: spec.role,
          dailyWage: desiredWagePaise,
          isActive: true,
        },
      });
      workersAdded += 1;
    } else {
      workersReused += 1;
      if (worker.dailyWage === 0n && desiredWagePaise > 0n) {
        worker = await prisma.worker.update({
          where: { id: worker.id },
          data: { dailyWage: desiredWagePaise },
        });
      }
    }

    const dates = getDateRangeInclusive(spec.startDate, END_DATE_STR);
    let addedDays = 0;
    let skippedDays = 0;

    for (const dt of dates) {
      const existingAtt = await prisma.attendance.findUnique({
        where: {
          workerId_date: {
            workerId: worker.id,
            date: dt,
          },
        },
      });

      if (existingAtt) {
        skippedDays += 1;
      } else {
        await prisma.attendance.create({
          data: {
            workerId: worker.id,
            siteId: site.id,
            date: dt,
            status: 'PRESENT',
          },
        });
        addedDays += 1;
      }
    }

    attendanceReport.push({
      id: worker.id,
      name: worker.name,
      role: worker.role,
      dailyWagePaise: Number(worker.dailyWage),
      addedDays,
      skippedDays,
      range: `${spec.startDate} to ${END_DATE_STR}`,
    });
  }

  // 3. Expenses (safe to re-run: match by siteId + itemName + date + amount)
  const expensesByDate = new Map();
  let totalExpenseAddedPaise = 0;

  for (const exp of EXPENSES_TO_ADD) {
    const dt = parseDateOnly(exp.date);
    const amountPaise = BigInt(exp.amountRupees) * 100n;

    if (!expensesByDate.has(exp.date)) {
      expensesByDate.set(exp.date, { addedCount: 0, skippedCount: 0, addedPaise: 0 });
    }
    const bucket = expensesByDate.get(exp.date);

    const existingExp = await prisma.expense.findFirst({
      where: {
        siteId: site.id,
        itemName: exp.itemName,
        date: dt,
        amount: amountPaise,
      },
    });

    if (existingExp) {
      bucket.skippedCount += 1;
    } else {
      await prisma.expense.create({
        data: {
          siteId: site.id,
          itemName: exp.itemName,
          amount: amountPaise,
          date: dt,
          shopName: '',
          category: exp.category,
        },
      });
      const numPaise = Number(amountPaise);
      bucket.addedCount += 1;
      bucket.addedPaise += numPaise;
      totalExpenseAddedPaise += numPaise;
    }
  }

  // 4. Print Summary
  console.log('\n=== WORKERS SUMMARY ===');
  console.log(`Workers added: ${workersAdded}, Workers reused: ${workersReused}`);
  for (const a of attendanceReport) {
    console.log(
      `  - ${a.name} (ID ${a.id}, ${a.role}, Wage: ${formatInr(a.dailyWagePaise)}): ` +
        `${a.addedDays} days added, ${a.skippedDays} skipped (${a.range})`
    );
  }

  console.log('\n=== EXPENSES SUMMARY ===');
  for (const [dateStr, info] of expensesByDate.entries()) {
    console.log(
      `  - ${dateStr}: ${info.addedCount} added (${formatInr(info.addedPaise)}), ${info.skippedCount} skipped`
    );
  }
  console.log(`Total expenses added by this run: ${formatInr(totalExpenseAddedPaise)}`);

  // 5. Confirm /api/sites/:id/summary reflection
  const summary = await getSiteSummary(site.id);
  console.log(`\n=== SITE SUMMARY (/api/sites/${site.id}/summary) ===`);
  console.log(`Contract: ${formatInr(summary.contractAmountPaise)}`);
  console.log(`Received: ${formatInr(summary.receivedPaise)}`);
  console.log(`Balance:  ${formatInr(summary.balancePaise)}`);
  console.log(`Total Material Expenses: ${formatInr(summary.totalMaterialExpensesPaise)}`);
  console.log(`Total Wages Earned:      ${formatInr(summary.totalWagesPaise)}`);
  console.log(`Actual Profit:           ${formatInr(summary.actualProfitPaise)}`);
  console.log('Wages earned per worker on this site:');
  for (const w of summary.workersAssigned) {
    console.log(
      `  - ${w.name} (${w.role}): ${w.totalDaysWorked} days @ ${formatInr(w.dailyWagePaise)}/day = ${formatInr(w.wagesEarnedPaise)}`
    );
  }
}

main()
  .catch((err) => {
    console.error('Failed to add Ashish Mane data:', err);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
