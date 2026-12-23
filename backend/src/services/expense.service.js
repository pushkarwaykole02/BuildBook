const prisma = require('../config/prisma');
const { AppError } = require('../middleware/errorHandler');
const { parseDateOnly, formatDateOnly } = require('../utils/dates');
const { toNumber } = require('../utils/money');

function serializeExpense(e) {
  return {
    id: e.id,
    siteId: e.siteId,
    siteName: e.site ? e.site.clientName : undefined,
    itemName: e.itemName,
    amountPaise: toNumber(e.amount),
    date: formatDateOnly(e.date),
    shopName: e.shopName,
    category: e.category,
    billPhotoUrl: e.billPhotoUrl,
    createdAt: e.createdAt,
    updatedAt: e.updatedAt,
  };
}

async function listExpenses({ siteId, category, from, to } = {}) {
  const where = {};
  if (siteId) where.siteId = siteId;
  if (category && category.trim()) {
    where.category = { equals: category.trim(), mode: 'insensitive' };
  }
  if (from || to) {
    where.date = {};
    if (from) where.date.gte = parseDateOnly(from);
    if (to) where.date.lte = parseDateOnly(to);
  }

  const expenses = await prisma.expense.findMany({
    where,
    include: { site: { select: { clientName: true } } },
    orderBy: [{ date: 'desc' }, { id: 'desc' }],
  });

  return expenses.map(serializeExpense);
}

async function getExpenseById(id) {
  const expense = await prisma.expense.findUnique({
    where: { id },
    include: { site: { select: { clientName: true } } },
  });
  if (!expense) {
    throw new AppError(404, 'Expense not found.', 'NOT_FOUND');
  }
  return serializeExpense(expense);
}

async function createExpense(data) {
  const site = await prisma.site.findUnique({ where: { id: data.siteId } });
  if (!site) {
    throw new AppError(404, 'Site not found.', 'NOT_FOUND');
  }

  const expense = await prisma.expense.create({
    data: {
      siteId: data.siteId,
      itemName: data.itemName.trim(),
      amount: BigInt(data.amountPaise),
      date: parseDateOnly(data.date),
      shopName: data.shopName.trim(),
      category: data.category.trim(),
      billPhotoUrl: data.billPhotoUrl ? data.billPhotoUrl.trim() : null,
    },
    include: { site: { select: { clientName: true } } },
  });
  return serializeExpense(expense);
}

async function updateExpense(id, data) {
  const existing = await prisma.expense.findUnique({ where: { id } });
  if (!existing) {
    throw new AppError(404, 'Expense not found.', 'NOT_FOUND');
  }

  if (data.siteId !== undefined) {
    const site = await prisma.site.findUnique({ where: { id: data.siteId } });
    if (!site) {
      throw new AppError(404, 'Site not found.', 'NOT_FOUND');
    }
  }

  const updateData = {};
  if (data.siteId !== undefined) updateData.siteId = data.siteId;
  if (data.itemName !== undefined) updateData.itemName = data.itemName.trim();
  if (data.amountPaise !== undefined) updateData.amount = BigInt(data.amountPaise);
  if (data.date !== undefined) updateData.date = parseDateOnly(data.date);
  if (data.shopName !== undefined) updateData.shopName = data.shopName.trim();
  if (data.category !== undefined) updateData.category = data.category.trim();
  if (data.billPhotoUrl !== undefined) {
    updateData.billPhotoUrl = data.billPhotoUrl ? data.billPhotoUrl.trim() : null;
  }

  const updated = await prisma.expense.update({
    where: { id },
    data: updateData,
    include: { site: { select: { clientName: true } } },
  });
  return serializeExpense(updated);
}

async function deleteExpense(id) {
  const existing = await prisma.expense.findUnique({ where: { id } });
  if (!existing) {
    throw new AppError(404, 'Expense not found.', 'NOT_FOUND');
  }
  await prisma.expense.delete({ where: { id } });
  return { deleted: true, id };
}

module.exports = {
  listExpenses,
  getExpenseById,
  createExpense,
  updateExpense,
  deleteExpense,
};
