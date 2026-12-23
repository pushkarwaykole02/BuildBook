const asyncHandler = require('../utils/asyncHandler');
const clientPaymentService = require('../services/clientPayment.service');

const listClientPayments = asyncHandler(async (req, res) => {
  const payments = await clientPaymentService.listClientPayments(req.query);
  res.json({ payments });
});

const getClientPayment = asyncHandler(async (req, res) => {
  const payment = await clientPaymentService.getClientPaymentById(req.params.id);
  res.json({ payment });
});

const createClientPayment = asyncHandler(async (req, res) => {
  const payment = await clientPaymentService.createClientPayment(req.body);
  res.status(201).json({ payment });
});

const updateClientPayment = asyncHandler(async (req, res) => {
  const payment = await clientPaymentService.updateClientPayment(req.params.id, req.body);
  res.json({ payment });
});

const deleteClientPayment = asyncHandler(async (req, res) => {
  const result = await clientPaymentService.deleteClientPayment(req.params.id);
  res.json(result);
});

module.exports = {
  listClientPayments,
  getClientPayment,
  createClientPayment,
  updateClientPayment,
  deleteClientPayment,
};
