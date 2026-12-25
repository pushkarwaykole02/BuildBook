const prisma = require('../config/prisma');
const { parseDateOnly, formatDateOnly } = require('../utils/dates');
const { toNumber, calcAttendanceWagePaise } = require('../utils/money');

function computeProfitReportData(sites, { from, to } = {}) {
  let totalContractBig = 0n;
  let totalReceivedBig = 0n;
  let totalWagesBig = 0n;
  let totalExpensesBig = 0n;
  let totalExpectedProfitBig = 0n;

  const siteBreakdowns = sites.map((site) => {
    let lifetimeReceivedBig = 0n;
    let periodReceivedBig = 0n;
    for (const p of site.clientPayments) {
      const pDate = formatDateOnly(p.date);
      lifetimeReceivedBig += BigInt(p.amount);
      if ((!from || pDate >= from) && (!to || pDate <= to)) {
        periodReceivedBig += BigInt(p.amount);
      }
    }

    let lifetimeWagesBig = 0n;
    let periodWagesBig = 0n;
    for (const a of site.attendances) {
      const aDate = formatDateOnly(a.date);
      const wage = calcAttendanceWagePaise(a.dayValue, a.worker.dailyWage);
      lifetimeWagesBig += wage;
      if ((!from || aDate >= from) && (!to || aDate <= to)) {
        periodWagesBig += wage;
      }
    }

    let lifetimeExpensesBig = 0n;
    let periodExpensesBig = 0n;
    for (const e of site.expenses) {
      const eDate = formatDateOnly(e.date);
      lifetimeExpensesBig += BigInt(e.amount);
      if ((!from || eDate >= from) && (!to || eDate <= to)) {
        periodExpensesBig += BigInt(e.amount);
      }
    }

    const contractBig = BigInt(site.contractAmount);
    const actualProfitBig = periodReceivedBig - (periodWagesBig + periodExpensesBig);
    const expectedProfitBig = contractBig - (lifetimeWagesBig + lifetimeExpensesBig);
    const balanceBig = contractBig - lifetimeReceivedBig;

    totalContractBig += contractBig;
    totalReceivedBig += periodReceivedBig;
    totalWagesBig += periodWagesBig;
    totalExpensesBig += periodExpensesBig;
    totalExpectedProfitBig += expectedProfitBig;

    return {
      siteId: site.id,
      clientName: site.clientName,
      address: site.address,
      status: site.status,
      contractAmountPaise: toNumber(contractBig),
      receivedPaise: toNumber(periodReceivedBig),
      wagesPaise: toNumber(periodWagesBig),
      expensesPaise: toNumber(periodExpensesBig),
      actualProfitPaise: toNumber(actualProfitBig),
      expectedProfitPaise: toNumber(expectedProfitBig),
      balancePaise: toNumber(balanceBig),
    };
  });

  const overallActualProfitBig =
    totalReceivedBig - (totalWagesBig + totalExpensesBig);

  return {
    from: from || null,
    to: to || null,
    totalContractPaise: toNumber(totalContractBig),
    totalReceivedPaise: toNumber(totalReceivedBig),
    totalWagesPaise: toNumber(totalWagesBig),
    totalExpensesPaise: toNumber(totalExpensesBig),
    overallActualProfitPaise: toNumber(overallActualProfitBig),
    overallExpectedProfitPaise: toNumber(totalExpectedProfitBig),
    sites: siteBreakdowns,
  };
}

async function getProfitReport({ from, to } = {}) {
  if (from) parseDateOnly(from);
  if (to) parseDateOnly(to);

  const sites = await prisma.site.findMany({
    orderBy: [{ status: 'asc' }, { startDate: 'desc' }],
    include: {
      clientPayments: { select: { amount: true, date: true } },
      expenses: { select: { amount: true, date: true } },
      attendances: {
        select: {
          date: true,
          dayValue: true,
          worker: { select: { dailyWage: true } },
        },
      },
    },
  });

  return computeProfitReportData(sites, { from, to });
}

module.exports = {
  computeProfitReportData,
  getProfitReport,
};
