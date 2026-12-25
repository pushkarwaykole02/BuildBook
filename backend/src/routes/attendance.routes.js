const express = require('express');
const { z } = require('zod');
const validate = require('../middleware/validate');
const attendanceController = require('../controllers/attendance.controller');
const {
  dateString,
  idParamSchema,
  optionalIntQuery,
  optionalDateQuery,
} = require('../utils/schemas');

const router = express.Router();

const listQuerySchema = z.object({
  date: optionalDateQuery,
  siteId: optionalIntQuery,
  workerId: optionalIntQuery,
  from: optionalDateQuery,
  to: optionalDateQuery,
});

const bulkBodySchema = z.object({
  date: dateString,
  entries: z
    .array(
      z.object({
        workerId: z.number().int().positive(),
        siteId: z.number().int().positive(),
        dayValue: z
          .number()
          .min(0, 'dayValue must be between 0 and 3')
          .max(3, 'dayValue must be between 0 and 3')
          .refine((v) => Number.isInteger(v * 2), {
            message: 'dayValue must be a multiple of 0.5 (0 to 3)',
          }),
      })
    )
    .min(1, 'At least one attendance entry is required')
    .max(500),
});

router.get('/', validate({ query: listQuerySchema }), attendanceController.listAttendance);
router.post('/bulk', validate({ body: bulkBodySchema }), attendanceController.bulkMarkAttendance);
router.delete('/:id', validate({ params: idParamSchema }), attendanceController.deleteAttendance);

module.exports = router;
