const express = require('express');
const { z } = require('zod');
const validate = require('../middleware/validate');
const clientPaymentController = require('../controllers/clientPayment.controller');
const {
  dateString,
  idParamSchema,
  optionalIntQuery,
  optionalDateQuery,
} = require('../utils/schemas');

const router = express.Router();

const listQuerySchema = z.object({
  siteId: optionalIntQuery,
  from: optionalDateQuery,
  to: optionalDateQuery,
});

const createClientPaymentBody = z.object({
  siteId: z.number().int().positive('Valid siteId is required'),
  amountPaise: z.number().int().positive('Amount must be greater than 0'),
  date: dateString,
  mode: z.enum(['CASH', 'UPI', 'CHEQUE']),
  note: z.string().trim().max(300).nullable().optional(),
});

const updateClientPaymentBody = createClientPaymentBody.partial();

router.get('/', validate({ query: listQuerySchema }), clientPaymentController.listClientPayments);
router.post('/', validate({ body: createClientPaymentBody }), clientPaymentController.createClientPayment);
router.get('/:id', validate({ params: idParamSchema }), clientPaymentController.getClientPayment);
router.put(
  '/:id',
  validate({ params: idParamSchema, body: updateClientPaymentBody }),
  clientPaymentController.updateClientPayment
);
router.patch(
  '/:id',
  validate({ params: idParamSchema, body: updateClientPaymentBody }),
  clientPaymentController.updateClientPayment
);
router.delete('/:id', validate({ params: idParamSchema }), clientPaymentController.deleteClientPayment);

module.exports = router;
