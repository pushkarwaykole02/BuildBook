const { z } = require('zod');
const { parseDateOnly, getMonthRange } = require('./dates');

const dateString = z
  .string()
  .regex(/^\d{4}-\d{2}-\d{2}$/, 'Date must be in YYYY-MM-DD format')
  .refine((val) => {
    try {
      parseDateOnly(val);
      return true;
    } catch {
      return false;
    }
  }, 'Invalid calendar date');

const monthString = z
  .string()
  .regex(/^\d{4}-\d{2}$/, 'Month must be in YYYY-MM format')
  .refine((val) => {
    try {
      getMonthRange(val);
      return true;
    } catch {
      return false;
    }
  }, 'Invalid month');

const idParamSchema = z.object({
  id: z.coerce.number().int().positive('ID must be a positive integer'),
});

const pinSchema = z.string().regex(/^\d{4,6}$/, 'PIN must be 4 to 6 digits');

const optionalIntQuery = z.preprocess(
  (v) => (v === '' || v === undefined ? undefined : v),
  z.coerce.number().int().positive().optional()
);

const optionalBooleanQuery = z.preprocess((v) => {
  if (v === '' || v === undefined) return undefined;
  if (v === 'true' || v === true) return true;
  if (v === 'false' || v === false) return false;
  return v;
}, z.boolean().optional());

const optionalDateQuery = z.preprocess(
  (v) => (v === '' || v === undefined ? undefined : v),
  dateString.optional()
);

const optionalMonthQuery = z.preprocess(
  (v) => (v === '' || v === undefined ? undefined : v),
  monthString.optional()
);

module.exports = {
  dateString,
  monthString,
  idParamSchema,
  pinSchema,
  optionalIntQuery,
  optionalBooleanQuery,
  optionalDateQuery,
  optionalMonthQuery,
};
