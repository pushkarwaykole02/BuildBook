const prisma = require('../config/prisma');
const { AppError } = require('../middleware/errorHandler');
const { parseDateOnly, formatDateOnly } = require('../utils/dates');
const { toNumber } = require('../utils/money');

function serializeClientPayment(p) {
  return {
    id: p.id,
    siteId: p.siteId,
    siteName: p.site ? p.site.clientName : undefined,
    amountPaise: toNumber(p.amount),
    date: formatDateOnly(p.date),
    mode: p.mode,
    note: p.note,
    createdAt: p.createdAt,
    updatedAt: p.updatedAt,
  };
}

async function listClientPayments({ siteId, from, to } = {}) {
  const where = {};
  if (siteId) where.siteId = siteId;
  if (from || to) {
    where.date = {};
    if (from) where.date.gte = parseDateOnly(from);
    if (to) where.date.lte = parseDateOnly(to);
  }

  const payments = await prisma.clientPayment.findMany({
    where,
    include: { site: { select: { clientName: true } } },
    orderBy: [{ date: 'desc' }, { id: 'desc' }],
  });

  return payments.map(serializeClientPayment);
}

async function getClientPaymentById(id) {
  const payment = await prisma.clientPayment.findUnique({
    where: { id },
    include: { site: { select: { clientName: true } } },
  });
  if (!payment) {
    throw new AppError(404, 'Client payment not found.', 'NOT_FOUND');
  }
  return serializeClientPayment(payment);
}

async function createClientPayment(data) {
  const site = await prisma.site.findUnique({ where: { id: data.siteId } });
  if (!site) {
    throw new AppError(404, 'Site not found.', 'NOT_FOUND');
  }

  const payment = await prisma.clientPayment.create({
    data: {
      siteId: data.siteId,
      amount: BigInt(data.amountPaise),
      date: parseDateOnly(data.date),
      mode: data.mode,
      note: data.note ? data.note.trim() : null,
    },
    include: { site: { select: { clientName: true } } },
  });
  return serializeClientPayment(payment);
}

async function updateClientPayment(id, data) {
  const existing = await prisma.clientPayment.findUnique({ where: { id } });
  if (!existing) {
    throw new AppError(404, 'Client payment not found.', 'NOT_FOUND');
  }

  if (data.siteId !== undefined) {
    const site = await prisma.site.findUnique({ where: { id: data.siteId } });
    if (!site) {
      throw new AppError(404, 'Site not found.', 'NOT_FOUND');
    }
  }

  const updateData = {};
  if (data.siteId !== undefined) updateData.siteId = data.siteId;
  if (data.amountPaise !== undefined) updateData.amount = BigInt(data.amountPaise);
  if (data.date !== undefined) updateData.date = parseDateOnly(data.date);
  if (data.mode !== undefined) updateData.mode = data.mode;
  if (data.note !== undefined) updateData.note = data.note ? data.note.trim() : null;

  const updated = await prisma.clientPayment.update({
    where: { id },
    data: updateData,
    include: { site: { select: { clientName: true } } },
  });
  return serializeClientPayment(updated);
}

async function deleteClientPayment(id) {
  const existing = await prisma.clientPayment.findUnique({ where: { id } });
  if (!existing) {
    throw new AppError(404, 'Client payment not found.', 'NOT_FOUND');
  }
  await prisma.clientPayment.delete({ where: { id } });
  return { deleted: true, id };
}

module.exports = {
  listClientPayments,
  getClientPaymentById,
  createClientPayment,
  updateClientPayment,
  deleteClientPayment,
};
