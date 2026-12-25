const prisma = require('../config/prisma');
const { AppError } = require('../middleware/errorHandler');
const { parseDateOnly, formatDateOnly } = require('../utils/dates');
const { toNumber, toDayValue, calcAttendanceWagePaise } = require('../utils/money');

function serializeSite(site) {
  return {
    id: site.id,
    clientName: site.clientName,
    clientPhone: site.clientPhone,
    address: site.address,
    contractAmountPaise: toNumber(site.contractAmount),
    startDate: formatDateOnly(site.startDate),
    endDate: formatDateOnly(site.endDate),
    status: site.status,
    createdAt: site.createdAt,
    updatedAt: site.updatedAt,
  };
}

async function listSites({ status, search } = {}) {
  const where = {};
  if (status) {
    where.status = status;
  }
  if (search && search.trim()) {
    const q = search.trim();
    where.OR = [
      { clientName: { contains: q, mode: 'insensitive' } },
      { address: { contains: q, mode: 'insensitive' } },
      { clientPhone: { contains: q, mode: 'insensitive' } },
    ];
  }

  const sites = await prisma.site.findMany({
    where,
    orderBy: [{ status: 'asc' }, { startDate: 'desc' }, { id: 'desc' }],
    include: {
      clientPayments: { select: { amount: true } },
      expenses: { select: { amount: true } },
      attendances: {
        select: {
          workerId: true,
          dayValue: true,
          worker: { select: { dailyWage: true } },
        },
      },
    },
  });

  return sites.map((site) => {
    let receivedBig = 0n;
    for (const p of site.clientPayments) receivedBig += p.amount;

    let expensesBig = 0n;
    for (const e of site.expenses) expensesBig += e.amount;

    let wagesBig = 0n;
    const workerIds = new Set();
    for (const a of site.attendances) {
      if (toDayValue(a.dayValue) > 0) workerIds.add(a.workerId);
      wagesBig += calcAttendanceWagePaise(a.dayValue, a.worker.dailyWage);
    }

    const contractPaise = toNumber(site.contractAmount);
    const receivedPaise = toNumber(receivedBig);
    const expensesPaise = toNumber(expensesBig);
    const wagesPaise = toNumber(wagesBig);

    return {
      ...serializeSite(site),
      receivedPaise,
      balancePaise: contractPaise - receivedPaise,
      totalExpensesPaise: expensesPaise,
      totalWagesPaise: wagesPaise,
      actualProfitPaise: receivedPaise - (wagesPaise + expensesPaise),
      expectedProfitPaise: contractPaise - (wagesPaise + expensesPaise),
      workersAssignedCount: workerIds.size,
    };
  });
}

async function getSiteById(id) {
  const site = await prisma.site.findUnique({ where: { id } });
  if (!site) {
    throw new AppError(404, 'Site not found.', 'NOT_FOUND');
  }
  return serializeSite(site);
}

async function createSite(data) {
  const site = await prisma.site.create({
    data: {
      clientName: data.clientName.trim(),
      clientPhone: data.clientPhone.trim(),
      address: data.address.trim(),
      contractAmount: BigInt(data.contractAmountPaise),
      startDate: parseDateOnly(data.startDate),
      endDate: data.endDate ? parseDateOnly(data.endDate) : null,
      status: data.status || 'ONGOING',
    },
  });
  return serializeSite(site);
}

async function updateSite(id, data) {
  const existing = await prisma.site.findUnique({ where: { id } });
  if (!existing) {
    throw new AppError(404, 'Site not found.', 'NOT_FOUND');
  }

  const updateData = {};
  if (data.clientName !== undefined) updateData.clientName = data.clientName.trim();
  if (data.clientPhone !== undefined) updateData.clientPhone = data.clientPhone.trim();
  if (data.address !== undefined) updateData.address = data.address.trim();
  if (data.contractAmountPaise !== undefined) {
    updateData.contractAmount = BigInt(data.contractAmountPaise);
  }
  if (data.startDate !== undefined) updateData.startDate = parseDateOnly(data.startDate);
  if (data.endDate !== undefined) {
    updateData.endDate = data.endDate ? parseDateOnly(data.endDate) : null;
  }
  if (data.status !== undefined) updateData.status = data.status;

  const updated = await prisma.site.update({
    where: { id },
    data: updateData,
  });
  return serializeSite(updated);
}

async function deleteSite(id) {
  const existing = await prisma.site.findUnique({ where: { id } });
  if (!existing) {
    throw new AppError(404, 'Site not found.', 'NOT_FOUND');
  }
  await prisma.site.delete({ where: { id } });
  return { deleted: true, id };
}

async function getSiteSummary(id) {
  const site = await prisma.site.findUnique({
    where: { id },
    include: {
      clientPayments: { orderBy: [{ date: 'desc' }, { id: 'desc' }] },
      expenses: { orderBy: [{ date: 'desc' }, { id: 'desc' }] },
      attendances: {
        orderBy: [{ date: 'desc' }],
        include: {
          worker: {
            select: { id: true, name: true, phone: true, role: true, dailyWage: true, isActive: true },
          },
        },
      },
    },
  });

  if (!site) {
    throw new AppError(404, 'Site not found.', 'NOT_FOUND');
  }

  let receivedBig = 0n;
  const clientPayments = site.clientPayments.map((p) => {
    receivedBig += p.amount;
    return {
      id: p.id,
      siteId: p.siteId,
      amountPaise: toNumber(p.amount),
      date: formatDateOnly(p.date),
      mode: p.mode,
      note: p.note,
    };
  });

  let expensesBig = 0n;
  const expenses = site.expenses.map((e) => {
    expensesBig += e.amount;
    return {
      id: e.id,
      siteId: e.siteId,
      itemName: e.itemName,
      amountPaise: toNumber(e.amount),
      date: formatDateOnly(e.date),
      shopName: e.shopName,
      category: e.category,
      billPhotoUrl: e.billPhotoUrl,
    };
  });

  let wagesBig = 0n;
  const workerMap = new Map();

  for (const att of site.attendances) {
    const dayVal = toDayValue(att.dayValue);
    const earned = calcAttendanceWagePaise(dayVal, att.worker.dailyWage);
    wagesBig += earned;

    if (!workerMap.has(att.workerId)) {
      workerMap.set(att.workerId, {
        workerId: att.worker.id,
        name: att.worker.name,
        phone: att.worker.phone,
        role: att.worker.role,
        dailyWagePaise: toNumber(att.worker.dailyWage),
        isActive: att.worker.isActive,
        presentDays: 0,
        halfDays: 0,
        absentDays: 0,
        totalDaysHalves: 0,
        wagesEarnedOnSiteBig: 0n,
        lastWorkedDate: null,
      });
    }

    const entry = workerMap.get(att.workerId);
    const dateStr = formatDateOnly(att.date);
    const halves = Math.round(dayVal * 2);
    entry.totalDaysHalves += halves;

    if (dayVal === 0) {
      entry.absentDays += 1;
    } else {
      const fullUnits = Math.floor(dayVal);
      const hasHalf = halves % 2 === 1 ? 1 : 0;
      entry.presentDays += fullUnits;
      entry.halfDays += hasHalf;
      if (!entry.lastWorkedDate || dateStr > entry.lastWorkedDate) {
        entry.lastWorkedDate = dateStr;
      }
    }
    entry.wagesEarnedOnSiteBig += earned;
  }

  const workersAssigned = Array.from(workerMap.values()).map((w) => ({
    workerId: w.workerId,
    name: w.name,
    phone: w.phone,
    role: w.role,
    dailyWagePaise: w.dailyWagePaise,
    isActive: w.isActive,
    presentDays: w.presentDays,
    halfDays: w.halfDays,
    absentDays: w.absentDays,
    totalDaysWorked: w.totalDaysHalves / 2,
    wagesEarnedPaise: toNumber(w.wagesEarnedOnSiteBig),
    lastWorkedDate: w.lastWorkedDate,
  }));

  const contractAmountPaise = toNumber(site.contractAmount);
  const receivedPaise = toNumber(receivedBig);
  const balancePaise = contractAmountPaise - receivedPaise;
  const totalMaterialExpensesPaise = toNumber(expensesBig);
  const totalWagesPaise = toNumber(wagesBig);
  const actualProfitPaise = receivedPaise - (totalWagesPaise + totalMaterialExpensesPaise);
  const expectedProfitPaise = contractAmountPaise - (totalWagesPaise + totalMaterialExpensesPaise);

  return {
    site: serializeSite(site),
    contractAmountPaise,
    receivedPaise,
    balancePaise,
    totalMaterialExpensesPaise,
    totalWagesPaise,
    actualProfitPaise,
    expectedProfitPaise,
    workersAssignedCount: workersAssigned.filter((w) => w.totalDaysWorked > 0).length,
    workersAssigned,
    clientPayments,
    expenses,
  };
}

module.exports = {
  serializeSite,
  listSites,
  getSiteById,
  createSite,
  updateSite,
  deleteSite,
  getSiteSummary,
};
