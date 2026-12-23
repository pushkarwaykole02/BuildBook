const asyncHandler = require('../utils/asyncHandler');
const workerPaymentService = require('../services/workerPayment.service');

const listWorkerPayments = asyncHandler(async (req, res) => {
  const payments = await workerPaymentService.listWorkerPayments(req.query);
  res.json({ payments });
});

const getWorkerPayment = asyncHandler(async (req, res) => {
  const payment = await workerPaymentService.getWorkerPaymentById(req.params.id);
  res.json({ payment });
});

const createWorkerPayment = asyncHandler(async (req, res) => {
  const payment = await workerPaymentService.createWorkerPayment(req.body);
  res.status(201).json({ payment });
});

const updateWorkerPayment = asyncHandler(async (req, res) => {
  const payment = await workerPaymentService.updateWorkerPayment(req.params.id, req.body);
  res.json({ payment });
});

const deleteWorkerPayment = asyncHandler(async (req, res) => {
  const result = await workerPaymentService.deleteWorkerPayment(req.params.id);
  res.json(result);
});

module.exports = {
  listWorkerPayments,
  getWorkerPayment,
  createWorkerPayment,
  updateWorkerPayment,
  deleteWorkerPayment,
};
