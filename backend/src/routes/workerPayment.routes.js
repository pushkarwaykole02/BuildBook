const express = require('express');
const { z } = require('zod');
const validate = require('../middleware/validate');
const workerPaymentController = require('../controllers/workerPayment.controller');
const {
  dateString,
  idParamSchema,
  optionalIntQuery,
  optionalDateQuery,
} = require('../utils/schemas');

const router = express.Router();

const listQuerySchema = z.object({
  workerId: optionalIntQuery,
  siteId: optionalIntQuery,
  type: z.enum(['ADVANCE', 'SALARY', 'BONUS']).optional(),
  from: optionalDateQuery,
  to: optionalDateQuery,
});

const createWorkerPaymentBody = z.object({
  workerId: z.number().int().positive('Valid workerId is required'),
  siteId: z.number().int().positive().nullable().optional(),
  amountPaise: z.number().int().positive('Amount must be greater than 0'),
  date: dateString,
  type: z.enum(['ADVANCE', 'SALARY', 'BONUS']),
  mode: z.enum(['CASH', 'UPI']),
  note: z.string().trim().max(300).nullable().optional(),
});

const updateWorkerPaymentBody = createWorkerPaymentBody.partial();

router.get('/', validate({ query: listQuerySchema }), workerPaymentController.listWorkerPayments);
router.post('/', validate({ body: createWorkerPaymentBody }), workerPaymentController.createWorkerPayment);
router.get('/:id', validate({ params: idParamSchema }), workerPaymentController.getWorkerPayment);
router.put(
  '/:id',
  validate({ params: idParamSchema, body: updateWorkerPaymentBody }),
  workerPaymentController.updateWorkerPayment
);
router.patch(
  '/:id',
  validate({ params: idParamSchema, body: updateWorkerPaymentBody }),
  workerPaymentController.updateWorkerPayment
);
router.delete('/:id', validate({ params: idParamSchema }), workerPaymentController.deleteWorkerPayment);

module.exports = router;
