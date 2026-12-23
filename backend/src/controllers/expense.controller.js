const asyncHandler = require('../utils/asyncHandler');
const expenseService = require('../services/expense.service');

const listExpenses = asyncHandler(async (req, res) => {
  const expenses = await expenseService.listExpenses(req.query);
  res.json({ expenses });
});

const getExpense = asyncHandler(async (req, res) => {
  const expense = await expenseService.getExpenseById(req.params.id);
  res.json({ expense });
});

const createExpense = asyncHandler(async (req, res) => {
  const expense = await expenseService.createExpense(req.body);
  res.status(201).json({ expense });
});

const updateExpense = asyncHandler(async (req, res) => {
  const expense = await expenseService.updateExpense(req.params.id, req.body);
  res.json({ expense });
});

const deleteExpense = asyncHandler(async (req, res) => {
  const result = await expenseService.deleteExpense(req.params.id);
  res.json(result);
});

module.exports = {
  listExpenses,
  getExpense,
  createExpense,
  updateExpense,
  deleteExpense,
};
