const prisma = require('../config/prisma');
const {
  parseDateOnly,
  getTodayIstDateString,
  getMonthRange,
} = require('../utils/dates');
const { toNumber, toDayValue, calcAttendanceWagePaise } = require('../utils/money');

async function getDashboard(dateStr) {
  const todayStr = dateStr || getTodayIstDateString();
  const todayDate = parseDateOnly(todayStr);
  const monthStr = todayStr.slice(0, 7);
  const { startDate: monthStart, endDate: monthEnd } = getMonthRange(monthStr);

  const [
    todayAttendance,
    sites,
    workers,
    monthClientPayments,
    monthAttendances,
    monthExpenses,
  ] = await Promise.all([
    prisma.attendance.findMany({
      where: {
        date: todayDate,
        dayValue: { gt: 0 },
      },
      select: { dayValue: true, siteId: true, workerId: true },
    }),
    prisma.site.findMany({
      include: {
        clientPayments: { select: { amount: true } },
      },
    }),
    prisma.worker.findMany({
      include: {
        attendances: { select: { dayValue: true } },
        workerPayments: { select: { amount: true } },
      },
    }),
    prisma.clientPayment.findMany({
      where: { date: { gte: monthStart, lte: monthEnd } },
      select: { amount: true },
    }),
    prisma.attendance.findMany({
      where: { date: { gte: monthStart, lte: monthEnd } },
      include: { worker: { select: { dailyWage: true } } },
    }),
    prisma.expense.findMany({
      where: { date: { gte: monthStart, lte: monthEnd } },
      select: { amount: true },
    }),
  ]);

  let presentToday = 0;
  let halfDayToday = 0;
  for (const a of todayAttendance) {
    const dv = toDayValue(a.dayValue);
    if (dv >= 1) presentToday += 1;
    else if (dv === 0.5) halfDayToday += 1;
  }

  let totalPendingFromClientsBig = 0n;
  let ongoingSitesCount = 0;
  for (const s of sites) {
    if (s.status === 'ONGOING') ongoingSitesCount += 1;
    let receivedBig = 0n;
    for (const p of s.clientPayments) receivedBig += p.amount;
    const balance = s.contractAmount - receivedBig;
    if (balance > 0n) {
      totalPendingFromClientsBig += balance;
    }
  }

  let totalOwedToWorkersBig = 0n;
  let totalAdvanceGivenToWorkersBig = 0n;
  let activeWorkersCount = 0;
  for (const w of workers) {
    if (w.isActive) activeWorkersCount += 1;
    let earnedBig = 0n;
    for (const a of w.attendances) {
      earnedBig += calcAttendanceWagePaise(a.dayValue, w.dailyWage);
    }
    let paidBig = 0n;
    for (const p of w.workerPayments) {
      paidBig += p.amount;
    }
    const remaining = earnedBig - paidBig;
    if (remaining > 0n) {
      totalOwedToWorkersBig += remaining;
    } else if (remaining < 0n) {
      totalAdvanceGivenToWorkersBig += -remaining;
    }
  }

  let thisMonthReceivedBig = 0n;
  for (const p of monthClientPayments) thisMonthReceivedBig += p.amount;

  let thisMonthWagesBig = 0n;
  for (const a of monthAttendances) {
    thisMonthWagesBig += calcAttendanceWagePaise(a.dayValue, a.worker.dailyWage);
  }

  let thisMonthExpensesBig = 0n;
  for (const e of monthExpenses) thisMonthExpensesBig += e.amount;

  const thisMonthProfitBig =
    thisMonthReceivedBig - (thisMonthWagesBig + thisMonthExpensesBig);

  return {
    todayDate: todayStr,
    month: monthStr,
    workersWorkingToday: presentToday + halfDayToday,
    presentToday,
    halfDayToday,
    totalPendingFromClientsPaise: toNumber(totalPendingFromClientsBig),
    totalOwedToWorkersPaise: toNumber(totalOwedToWorkersBig),
    totalAdvanceGivenToWorkersPaise: toNumber(totalAdvanceGivenToWorkersBig),
    thisMonthReceivedPaise: toNumber(thisMonthReceivedBig),
    thisMonthWagesPaise: toNumber(thisMonthWagesBig),
    thisMonthExpensesPaise: toNumber(thisMonthExpensesBig),
    thisMonthProfitPaise: toNumber(thisMonthProfitBig),
    ongoingSitesCount,
    totalSitesCount: sites.length,
    activeWorkersCount,
    totalWorkersCount: workers.length,
  };
}

module.exports = {
  getDashboard,
};
