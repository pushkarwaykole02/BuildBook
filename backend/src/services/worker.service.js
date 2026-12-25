const prisma = require('../config/prisma');
const { AppError } = require('../middleware/errorHandler');
const {
  formatDateOnly,
  getCurrentIstMonthString,
  getMonthRange,
} = require('../utils/dates');
const { toNumber, toDayValue, calcAttendanceWagePaise } = require('../utils/money');

function serializeWorker(w) {
  return {
    id: w.id,
    name: w.name,
    phone: w.phone,
    role: w.role,
    dailyWagePaise: toNumber(w.dailyWage),
    isActive: w.isActive,
    createdAt: w.createdAt,
    updatedAt: w.updatedAt,
  };
}

function computeWorkerBalanceFromRecords(dailyWage, attendances, payments) {
  let earnedBig = 0n;
  let presentDays = 0;
  let halfDays = 0;
  let absentDays = 0;
  let totalDaysHalves = 0;

  for (const att of attendances) {
    const dayVal = toDayValue(att.dayValue);
    const halves = Math.round(dayVal * 2);
    earnedBig += calcAttendanceWagePaise(dayVal, dailyWage);
    totalDaysHalves += halves;
    if (dayVal === 0) {
      absentDays += 1;
    } else {
      presentDays += Math.floor(dayVal);
      if (halves % 2 === 1) halfDays += 1;
    }
  }

  let paidBig = 0n;
  for (const p of payments) {
    paidBig += BigInt(p.amount);
  }

  const remainingBig = earnedBig - paidBig;
  const remainingPaise = toNumber(remainingBig);

  return {
    presentDays,
    halfDays,
    absentDays,
    totalDaysWorked: totalDaysHalves / 2,
    totalEarnedPaise: toNumber(earnedBig),
    totalPaidPaise: toNumber(paidBig),
    remainingPaise,
    isAdvanceGiven: remainingPaise < 0,
    salaryToPayPaise: remainingPaise > 0 ? remainingPaise : 0,
    advanceGivenPaise: remainingPaise < 0 ? Math.abs(remainingPaise) : 0,
  };
}

function computeWorkerStatementData({ worker, month, attendances, payments }) {
  const { startDate, endDate, startStr, endStr } = getMonthRange(month);
  const dailyWage = BigInt(worker.dailyWage);

  let earnedBeforeBig = 0n;
  let paidBeforeBig = 0n;

  let presentDays = 0;
  let halfDays = 0;
  let absentDays = 0;
  let totalDaysHalves = 0;
  const absentDates = [];
  const attendanceRecords = [];
  let earnedThisMonthBig = 0n;

  for (const att of attendances) {
    const attDateStr = formatDateOnly(att.date);
    const dayVal = toDayValue(att.dayValue);
    if (attDateStr < startStr) {
      earnedBeforeBig += calcAttendanceWagePaise(dayVal, dailyWage);
    } else if (attDateStr <= endStr) {
      const wageForDay = calcAttendanceWagePaise(dayVal, dailyWage);
      const halves = Math.round(dayVal * 2);
      earnedThisMonthBig += wageForDay;
      totalDaysHalves += halves;
      if (dayVal === 0) {
        absentDays += 1;
        absentDates.push(attDateStr);
      } else {
        presentDays += Math.floor(dayVal);
        if (halves % 2 === 1) halfDays += 1;
      }

      attendanceRecords.push({
        id: att.id,
        date: attDateStr,
        dayValue: dayVal,
        siteId: att.siteId,
        siteName: att.site ? att.site.clientName : undefined,
        earnedPaise: toNumber(wageForDay),
      });
    }
  }

  const monthPayments = [];
  const advances = [];
  let totalAdvancesBig = 0n;
  let totalSalaryBig = 0n;
  let totalBonusBig = 0n;
  let totalPaidThisMonthBig = 0n;

  for (const p of payments) {
    const payDateStr = formatDateOnly(p.date);
    const amt = BigInt(p.amount);
    if (payDateStr < startStr) {
      paidBeforeBig += amt;
    } else if (payDateStr <= endStr) {
      totalPaidThisMonthBig += amt;
      if (p.type === 'ADVANCE') totalAdvancesBig += amt;
      else if (p.type === 'SALARY') totalSalaryBig += amt;
      else if (p.type === 'BONUS') totalBonusBig += amt;

      const serializedPayment = {
        id: p.id,
        workerId: p.workerId,
        siteId: p.siteId,
        siteName: p.site ? p.site.clientName : null,
        amountPaise: toNumber(amt),
        date: payDateStr,
        type: p.type,
        mode: p.mode,
        note: p.note,
      };
      monthPayments.push(serializedPayment);
      if (p.type === 'ADVANCE') {
        advances.push(serializedPayment);
      }
    }
  }

  const openingBalanceBig = earnedBeforeBig - paidBeforeBig;
  const remainingBig = openingBalanceBig + earnedThisMonthBig - totalPaidThisMonthBig;

  const openingBalancePaise = toNumber(openingBalanceBig);
  const remainingPaise = toNumber(remainingBig);

  return {
    worker: serializeWorker(worker),
    month,
    periodStart: formatDateOnly(startDate),
    periodEnd: formatDateOnly(endDate),
    presentDays,
    halfDays,
    absentDays,
    totalDaysWorked: totalDaysHalves / 2,
    absentDates,
    attendanceRecords,
    openingBalancePaise,
    carryForwardAdvancePaise: openingBalancePaise < 0 ? Math.abs(openingBalancePaise) : 0,
    previousUnpaidPaise: openingBalancePaise > 0 ? openingBalancePaise : 0,
    earnedPaise: toNumber(earnedThisMonthBig),
    totalAdvancesPaise: toNumber(totalAdvancesBig),
    totalSalaryPaise: toNumber(totalSalaryBig),
    totalBonusPaise: toNumber(totalBonusBig),
    totalPaidPaise: toNumber(totalPaidThisMonthBig),
    advances,
    payments: monthPayments,
    remainingPaise,
    isAdvanceGiven: remainingPaise < 0,
    salaryToPayPaise: remainingPaise > 0 ? remainingPaise : 0,
    advanceGivenPaise: remainingPaise < 0 ? Math.abs(remainingPaise) : 0,
  };
}

async function listWorkers({ isActive, role, search } = {}) {
  const where = {};
  if (isActive !== undefined) {
    where.isActive = isActive;
  }
  if (role && role.trim()) {
    where.role = { equals: role.trim(), mode: 'insensitive' };
  }
  if (search && search.trim()) {
    const q = search.trim();
    where.OR = [
      { name: { contains: q, mode: 'insensitive' } },
      { phone: { contains: q, mode: 'insensitive' } },
      { role: { contains: q, mode: 'insensitive' } },
    ];
  }

  const workers = await prisma.worker.findMany({
    where,
    orderBy: [{ isActive: 'desc' }, { name: 'asc' }],
    include: {
      attendances: { select: { dayValue: true } },
      workerPayments: { select: { amount: true } },
    },
  });

  return workers.map((w) => {
    const summary = computeWorkerBalanceFromRecords(
      w.dailyWage,
      w.attendances,
      w.workerPayments
    );
    return {
      ...serializeWorker(w),
      ...summary,
    };
  });
}

async function getWorkerById(id) {
  const worker = await prisma.worker.findUnique({
    where: { id },
    include: {
      attendances: {
        orderBy: [{ date: 'desc' }],
        include: { site: { select: { id: true, clientName: true } } },
      },
      workerPayments: {
        orderBy: [{ date: 'desc' }, { id: 'desc' }],
        include: { site: { select: { id: true, clientName: true } } },
      },
    },
  });

  if (!worker) {
    throw new AppError(404, 'Worker not found.', 'NOT_FOUND');
  }

  const summary = computeWorkerBalanceFromRecords(
    worker.dailyWage,
    worker.attendances,
    worker.workerPayments
  );

  const payments = worker.workerPayments.map((p) => ({
    id: p.id,
    workerId: p.workerId,
    siteId: p.siteId,
    siteName: p.site ? p.site.clientName : null,
    amountPaise: toNumber(p.amount),
    date: formatDateOnly(p.date),
    type: p.type,
    mode: p.mode,
    note: p.note,
  }));

  const recentAttendance = worker.attendances.slice(0, 31).map((a) => ({
    id: a.id,
    workerId: a.workerId,
    siteId: a.siteId,
    siteName: a.site ? a.site.clientName : null,
    date: formatDateOnly(a.date),
    dayValue: toDayValue(a.dayValue),
  }));

  return {
    ...serializeWorker(worker),
    ...summary,
    payments,
    recentAttendance,
  };
}

async function createWorker(data) {
  const worker = await prisma.worker.create({
    data: {
      name: data.name.trim(),
      phone: data.phone.trim(),
      role: data.role.trim(),
      dailyWage: BigInt(data.dailyWagePaise),
      isActive: data.isActive !== undefined ? data.isActive : true,
    },
  });
  return serializeWorker(worker);
}

async function updateWorker(id, data) {
  const existing = await prisma.worker.findUnique({ where: { id } });
  if (!existing) {
    throw new AppError(404, 'Worker not found.', 'NOT_FOUND');
  }

  const updateData = {};
  if (data.name !== undefined) updateData.name = data.name.trim();
  if (data.phone !== undefined) updateData.phone = data.phone.trim();
  if (data.role !== undefined) updateData.role = data.role.trim();
  if (data.dailyWagePaise !== undefined) updateData.dailyWage = BigInt(data.dailyWagePaise);
  if (data.isActive !== undefined) updateData.isActive = data.isActive;

  const updated = await prisma.worker.update({
    where: { id },
    data: updateData,
  });
  return serializeWorker(updated);
}

async function deleteWorker(id) {
  const existing = await prisma.worker.findUnique({ where: { id } });
  if (!existing) {
    throw new AppError(404, 'Worker not found.', 'NOT_FOUND');
  }
  await prisma.worker.delete({ where: { id } });
  return { deleted: true, id };
}

async function getWorkerStatement(workerId, monthStr) {
  const month = monthStr || getCurrentIstMonthString();
  const { endDate } = getMonthRange(month);

  const worker = await prisma.worker.findUnique({ where: { id: workerId } });
  if (!worker) {
    throw new AppError(404, 'Worker not found.', 'NOT_FOUND');
  }

  const [attendances, payments] = await Promise.all([
    prisma.attendance.findMany({
      where: {
        workerId,
        date: { lte: endDate },
      },
      include: { site: { select: { id: true, clientName: true } } },
      orderBy: [{ date: 'asc' }],
    }),
    prisma.workerPayment.findMany({
      where: {
        workerId,
        date: { lte: endDate },
      },
      include: { site: { select: { id: true, clientName: true } } },
      orderBy: [{ date: 'desc' }, { id: 'desc' }],
    }),
  ]);

  return computeWorkerStatementData({ worker, month, attendances, payments });
}

module.exports = {
  serializeWorker,
  computeWorkerBalanceFromRecords,
  computeWorkerStatementData,
  listWorkers,
  getWorkerById,
  createWorker,
  updateWorker,
  deleteWorker,
  getWorkerStatement,
};
