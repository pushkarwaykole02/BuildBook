const express = require('express');
const { z } = require('zod');
const validate = require('../middleware/validate');
const workerController = require('../controllers/worker.controller');
const {
  idParamSchema,
  optionalBooleanQuery,
  optionalMonthQuery,
} = require('../utils/schemas');

const router = express.Router();

const listQuerySchema = z.object({
  isActive: optionalBooleanQuery,
  role: z.string().optional(),
  search: z.string().optional(),
});

const statementQuerySchema = z.object({
  month: optionalMonthQuery,
});

const createWorkerBody = z.object({
  name: z.string().trim().min(1, 'Worker name is required').max(120),
  phone: z.string().trim().min(6, 'Worker phone is required').max(20),
  role: z.string().trim().min(1, 'Worker role is required').max(60),
  dailyWagePaise: z.number().int().nonnegative('Daily wage must be 0 or more'),
  isActive: z.boolean().optional(),
});

const updateWorkerBody = createWorkerBody.partial();

router.get('/', validate({ query: listQuerySchema }), workerController.listWorkers);
router.post('/', validate({ body: createWorkerBody }), workerController.createWorker);
router.get('/:id', validate({ params: idParamSchema }), workerController.getWorker);
router.get(
  '/:id/statement',
  validate({ params: idParamSchema, query: statementQuerySchema }),
  workerController.getWorkerStatement
);
router.put('/:id', validate({ params: idParamSchema, body: updateWorkerBody }), workerController.updateWorker);
router.patch('/:id', validate({ params: idParamSchema, body: updateWorkerBody }), workerController.updateWorker);
router.delete('/:id', validate({ params: idParamSchema }), workerController.deleteWorker);

module.exports = router;
