const prisma = require('../config/prisma');
const { AppError } = require('../middleware/errorHandler');
const { parseDateOnly, formatDateOnly } = require('../utils/dates');
const { toNumber } = require('../utils/money');

function serializeWorkerPayment(p) {
  return {
    id: p.id,
    workerId: p.workerId,
    workerName: p.worker ? p.worker.name : undefined,
    siteId: p.siteId,
    siteName: p.site ? p.site.clientName : null,
    amountPaise: toNumber(p.amount),
    date: formatDateOnly(p.date),
    type: p.type,
    mode: p.mode,
    note: p.note,
    createdAt: p.createdAt,
    updatedAt: p.updatedAt,
  };
}

async function listWorkerPayments({ workerId, siteId, type, from, to } = {}) {
  const where = {};
  if (workerId) where.workerId = workerId;
  if (siteId) where.siteId = siteId;
  if (type) where.type = type;
  if (from || to) {
    where.date = {};
    if (from) where.date.gte = parseDateOnly(from);
    if (to) where.date.lte = parseDateOnly(to);
  }

  const payments = await prisma.workerPayment.findMany({
    where,
    include: {
      worker: { select: { name: true } },
      site: { select: { clientName: true } },
    },
    orderBy: [{ date: 'desc' }, { id: 'desc' }],
  });

  return payments.map(serializeWorkerPayment);
}

async function getWorkerPaymentById(id) {
  const payment = await prisma.workerPayment.findUnique({
    where: { id },
    include: {
      worker: { select: { name: true } },
      site: { select: { clientName: true } },
    },
  });
  if (!payment) {
    throw new AppError(404, 'Worker payment not found.', 'NOT_FOUND');
  }
  return serializeWorkerPayment(payment);
}

async function createWorkerPayment(data) {
  const worker = await prisma.worker.findUnique({ where: { id: data.workerId } });
  if (!worker) {
    throw new AppError(404, 'Worker not found.', 'NOT_FOUND');
  }

  if (data.siteId !== undefined && data.siteId !== null) {
    const site = await prisma.site.findUnique({ where: { id: data.siteId } });
    if (!site) {
      throw new AppError(404, 'Site not found.', 'NOT_FOUND');
    }
  }

  const payment = await prisma.workerPayment.create({
    data: {
      workerId: data.workerId,
      siteId: data.siteId ?? null,
      amount: BigInt(data.amountPaise),
      date: parseDateOnly(data.date),
      type: data.type,
      mode: data.mode,
      note: data.note ? data.note.trim() : null,
    },
    include: {
      worker: { select: { name: true } },
      site: { select: { clientName: true } },
    },
  });
  return serializeWorkerPayment(payment);
}

async function updateWorkerPayment(id, data) {
  const existing = await prisma.workerPayment.findUnique({ where: { id } });
  if (!existing) {
    throw new AppError(404, 'Worker payment not found.', 'NOT_FOUND');
  }

  if (data.workerId !== undefined) {
    const worker = await prisma.worker.findUnique({ where: { id: data.workerId } });
    if (!worker) {
      throw new AppError(404, 'Worker not found.', 'NOT_FOUND');
    }
  }

  if (data.siteId !== undefined && data.siteId !== null) {
    const site = await prisma.site.findUnique({ where: { id: data.siteId } });
    if (!site) {
      throw new AppError(404, 'Site not found.', 'NOT_FOUND');
    }
  }

  const updateData = {};
  if (data.workerId !== undefined) updateData.workerId = data.workerId;
  if (data.siteId !== undefined) updateData.siteId = data.siteId;
  if (data.amountPaise !== undefined) updateData.amount = BigInt(data.amountPaise);
  if (data.date !== undefined) updateData.date = parseDateOnly(data.date);
  if (data.type !== undefined) updateData.type = data.type;
  if (data.mode !== undefined) updateData.mode = data.mode;
  if (data.note !== undefined) updateData.note = data.note ? data.note.trim() : null;

  const updated = await prisma.workerPayment.update({
    where: { id },
    data: updateData,
    include: {
      worker: { select: { name: true } },
      site: { select: { clientName: true } },
    },
  });
  return serializeWorkerPayment(updated);
}

async function deleteWorkerPayment(id) {
  const existing = await prisma.workerPayment.findUnique({ where: { id } });
  if (!existing) {
    throw new AppError(404, 'Worker payment not found.', 'NOT_FOUND');
  }
  await prisma.workerPayment.delete({ where: { id } });
  return { deleted: true, id };
}

module.exports = {
  listWorkerPayments,
  getWorkerPaymentById,
  createWorkerPayment,
  updateWorkerPayment,
  deleteWorkerPayment,
};
