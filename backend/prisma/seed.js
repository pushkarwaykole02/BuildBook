require('dotenv').config();
const bcrypt = require('bcrypt');
const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient();

function toUtcDate(dateStr) {
  return new Date(`${dateStr}T00:00:00.000Z`);
}

function formatIstDate(date) {
  // Format date in IST (Asia/Kolkata) as YYYY-MM-DD
  return new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Asia/Kolkata',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).format(date);
}

function daysAgoDate(daysAgo) {
  const d = new Date(Date.now() - daysAgo * 24 * 60 * 60 * 1000);
  return toUtcDate(formatIstDate(d));
}

async function main() {
  const ownerName = process.env.SEED_OWNER_NAME || 'Ramesh Patil';
  const ownerPhone = process.env.SEED_OWNER_PHONE || '9876543210';
  const ownerUsername = process.env.SEED_OWNER_USERNAME || 'owner';
  const ownerPin = process.env.SEED_OWNER_PIN || '1234';

  const pinHash = await bcrypt.hash(ownerPin, 10);

  const user = await prisma.user.upsert({
    where: { phone: ownerPhone },
    update: {
      name: ownerName,
      username: ownerUsername,
      pinHash,
    },
    create: {
      name: ownerName,
      phone: ownerPhone,
      username: ownerUsername,
      pinHash,
    },
  });

  console.log(`Seeded owner user: ${user.name} (phone: ${user.phone}, username: ${user.username})`);

  const existingSites = await prisma.site.count();
  if (existingSites > 0) {
    console.log('Sample sites already exist; skipping sample data seeding.');
    return;
  }

  // 3 Sites (amounts in paise: ₹1 = 100 paise)
  const site1 = await prisma.site.create({
    data: {
      clientName: 'Suresh Kulkarni',
      clientPhone: '9822011223',
      address: 'Flat 302, Sai Residency, Kothrud, Pune',
      contractAmount: BigInt(450000 * 100), // ₹4,50,000
      startDate: daysAgoDate(25),
      status: 'ONGOING',
    },
  });

  const site2 = await prisma.site.create({
    data: {
      clientName: 'Meera Deshmukh',
      clientPhone: '9823044556',
      address: 'Bungalow 14, Baner Road, Pune',
      contractAmount: BigInt(825000 * 100), // ₹8,25,000
      startDate: daysAgoDate(18),
      status: 'ONGOING',
    },
  });

  const site3 = await prisma.site.create({
    data: {
      clientName: 'Anil Sharma',
      clientPhone: '9765077889',
      address: '204, Green Park Apartments, Wakad, Pune',
      contractAmount: BigInt(210000 * 100), // ₹2,10,000
      startDate: daysAgoDate(45),
      endDate: daysAgoDate(5),
      status: 'COMPLETED',
    },
  });

  // Client Payments
  await prisma.clientPayment.createMany({
    data: [
      {
        siteId: site1.id,
        amount: BigInt(150000 * 100),
        date: daysAgoDate(24),
        mode: 'UPI',
        note: 'Booking advance',
      },
      {
        siteId: site1.id,
        amount: BigInt(125000 * 100),
        date: daysAgoDate(10),
        mode: 'CHEQUE',
        note: 'Tile work milestone',
      },
      {
        siteId: site2.id,
        amount: BigInt(300000 * 100),
        date: daysAgoDate(17),
        mode: 'CHEQUE',
        note: 'Initial mobilization advance',
      },
      {
        siteId: site2.id,
        amount: BigInt(150000 * 100),
        date: daysAgoDate(4),
        mode: 'UPI',
        note: 'Kitchen & wardrobe stage',
      },
      {
        siteId: site3.id,
        amount: BigInt(100000 * 100),
        date: daysAgoDate(44),
        mode: 'CASH',
        note: 'Advance payment',
      },
      {
        siteId: site3.id,
        amount: BigInt(110000 * 100),
        date: daysAgoDate(5),
        mode: 'UPI',
        note: 'Final settlement',
      },
    ],
  });

  // 6 Workers
  const workersData = [
    { name: 'Raju Mistri', phone: '9811001101', role: 'Mason', dailyWage: BigInt(850 * 100) },
    { name: 'Sunil Pawar', phone: '9811001102', role: 'Helper', dailyWage: BigInt(550 * 100) },
    { name: 'Mahesh Sutar', phone: '9811001103', role: 'Carpenter', dailyWage: BigInt(950 * 100) },
    { name: 'Vikram Kale', phone: '9811001104', role: 'Painter', dailyWage: BigInt(800 * 100) },
    { name: 'Deepak Joshi', phone: '9811001105', role: 'Electrician', dailyWage: BigInt(900 * 100) },
    { name: 'Santosh Yadav', phone: '9811001106', role: 'Helper', dailyWage: BigInt(500 * 100) },
  ];

  const workers = [];
  for (const w of workersData) {
    workers.push(await prisma.worker.create({ data: w }));
  }

  // Attendance for the last 7 days (0 = today, 1..6 = past 6 days)
  const attendanceRows = [];
  for (let d = 6; d >= 0; d--) {
    const date = daysAgoDate(d);
    // Workers 0, 1, 3 on Site 1; Workers 2, 4, 5 on Site 2
    attendanceRows.push(
      { workerId: workers[0].id, siteId: site1.id, date, status: d === 2 ? 'HALF_DAY' : 'PRESENT' },
      { workerId: workers[1].id, siteId: site1.id, date, status: d === 4 ? 'ABSENT' : 'PRESENT' },
      { workerId: workers[3].id, siteId: site1.id, date, status: d === 1 ? 'ABSENT' : 'PRESENT' },
      { workerId: workers[2].id, siteId: site2.id, date, status: 'PRESENT' },
      { workerId: workers[4].id, siteId: site2.id, date, status: d === 3 ? 'HALF_DAY' : 'PRESENT' },
      { workerId: workers[5].id, siteId: site2.id, date, status: d === 0 ? 'HALF_DAY' : 'PRESENT' }
    );
  }

  // Historical attendance on Site 3 (completed)
  for (let d = 20; d >= 15; d--) {
    const date = daysAgoDate(d);
    attendanceRows.push(
      { workerId: workers[0].id, siteId: site3.id, date, status: 'PRESENT' },
      { workerId: workers[1].id, siteId: site3.id, date, status: 'PRESENT' },
      { workerId: workers[3].id, siteId: site3.id, date, status: 'PRESENT' }
    );
  }

  await prisma.attendance.createMany({
    data: attendanceRows,
    skipDuplicates: true,
  });

  // Worker Payments
  await prisma.workerPayment.createMany({
    data: [
      {
        workerId: workers[0].id,
        siteId: site1.id,
        amount: BigInt(2000 * 100),
        date: daysAgoDate(4),
        type: 'ADVANCE',
        mode: 'CASH',
        note: 'Weekly kharchi',
      },
      {
        workerId: workers[0].id,
        siteId: site3.id,
        amount: BigInt(5100 * 100),
        date: daysAgoDate(10),
        type: 'SALARY',
        mode: 'UPI',
        note: 'Wakad site wages',
      },
      {
        workerId: workers[1].id,
        siteId: site1.id,
        amount: BigInt(1500 * 100),
        date: daysAgoDate(3),
        type: 'ADVANCE',
        mode: 'UPI',
        note: 'Family medical need',
      },
      {
        workerId: workers[2].id,
        siteId: site2.id,
        amount: BigInt(8000 * 100), // Deliberately higher than recent earned to demonstrate "Advance given"
        date: daysAgoDate(2),
        type: 'ADVANCE',
        mode: 'CASH',
        note: 'Festival advance',
      },
      {
        workerId: workers[4].id,
        siteId: site2.id,
        amount: BigInt(1000 * 100),
        date: daysAgoDate(1),
        type: 'BONUS',
        mode: 'UPI',
        note: 'On-time DB board work',
      },
    ],
  });

  // Expenses
  await prisma.expense.createMany({
    data: [
      {
        siteId: site1.id,
        itemName: 'Ultratech Cement (40 bags)',
        amount: BigInt(16400 * 100),
        date: daysAgoDate(12),
        shopName: 'Mahalaxmi Traders',
        category: 'Cement & Sand',
      },
      {
        siteId: site1.id,
        itemName: 'Kajaria Vitrified Tiles',
        amount: BigInt(48500 * 100),
        date: daysAgoDate(8),
        shopName: 'Pune Ceramic Hub',
        category: 'Tiles & Marble',
      },
      {
        siteId: site2.id,
        itemName: 'Century Marine Plywood (18mm)',
        amount: BigInt(62000 * 100),
        date: daysAgoDate(6),
        shopName: 'Deccan Timber & Ply',
        category: 'Wood & Plywood',
      },
      {
        siteId: site2.id,
        itemName: 'Polycab Copper Wire & MCBs',
        amount: BigInt(24300 * 100),
        date: daysAgoDate(3),
        shopName: 'Om Electricals',
        category: 'Electrical',
      },
      {
        siteId: site3.id,
        itemName: 'Asian Paints Royale Emulsion',
        amount: BigInt(31200 * 100),
        date: daysAgoDate(18),
        shopName: 'Shree Colour Mart',
        category: 'Paint & Putty',
      },
    ],
  });

  console.log('Sample data seeded successfully: 3 sites, 6 workers, attendance, payments, and expenses.');
}

main()
  .catch((err) => {
    console.error('Seed failed:', err);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
