const express = require('express');
const { z } = require('zod');
const validate = require('../middleware/validate');
const expenseController = require('../controllers/expense.controller');
const {
  dateString,
  idParamSchema,
  optionalIntQuery,
  optionalDateQuery,
} = require('../utils/schemas');

const router = express.Router();

const listQuerySchema = z.object({
  siteId: optionalIntQuery,
  category: z.string().optional(),
  from: optionalDateQuery,
  to: optionalDateQuery,
});

const createExpenseBody = z.object({
  siteId: z.number().int().positive('Valid siteId is required'),
  itemName: z.string().trim().min(1, 'Item name is required').max(150),
  amountPaise: z.number().int().positive('Amount must be greater than 0'),
  date: dateString,
  shopName: z.string().trim().min(1, 'Shop name is required').max(150),
  category: z.string().trim().min(1, 'Category is required').max(80),
  billPhotoUrl: z.string().trim().url('Invalid bill photo URL').nullable().optional().or(z.literal('')),
});

const updateExpenseBody = createExpenseBody.partial();

router.get('/', validate({ query: listQuerySchema }), expenseController.listExpenses);
router.post('/', validate({ body: createExpenseBody }), expenseController.createExpense);
router.get('/:id', validate({ params: idParamSchema }), expenseController.getExpense);
router.put('/:id', validate({ params: idParamSchema, body: updateExpenseBody }), expenseController.updateExpense);
router.patch('/:id', validate({ params: idParamSchema, body: updateExpenseBody }), expenseController.updateExpense);
router.delete('/:id', validate({ params: idParamSchema }), expenseController.deleteExpense);

module.exports = router;
