const asyncHandler = require('../utils/asyncHandler');
const workerService = require('../services/worker.service');

const listWorkers = asyncHandler(async (req, res) => {
  const workers = await workerService.listWorkers(req.query);
  res.json({ workers });
});

const getWorker = asyncHandler(async (req, res) => {
  const worker = await workerService.getWorkerById(req.params.id);
  res.json({ worker });
});

const createWorker = asyncHandler(async (req, res) => {
  const worker = await workerService.createWorker(req.body);
  res.status(201).json({ worker });
});

const updateWorker = asyncHandler(async (req, res) => {
  const worker = await workerService.updateWorker(req.params.id, req.body);
  res.json({ worker });
});

const deleteWorker = asyncHandler(async (req, res) => {
  const result = await workerService.deleteWorker(req.params.id);
  res.json(result);
});

const getWorkerStatement = asyncHandler(async (req, res) => {
  const statement = await workerService.getWorkerStatement(req.params.id, req.query.month);
  res.json(statement);
});

module.exports = {
  listWorkers,
  getWorker,
  createWorker,
  updateWorker,
  deleteWorker,
  getWorkerStatement,
};
