const express = require('express');
const { z } = require('zod');
const validate = require('../middleware/validate');
const reportController = require('../controllers/report.controller');
const { optionalDateQuery } = require('../utils/schemas');

const router = express.Router();

const profitQuerySchema = z.object({
  from: optionalDateQuery,
  to: optionalDateQuery,
});

router.get('/profit', validate({ query: profitQuerySchema }), reportController.getProfitReport);

module.exports = router;
