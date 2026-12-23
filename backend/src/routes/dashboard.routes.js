const express = require('express');
const { z } = require('zod');
const validate = require('../middleware/validate');
const dashboardController = require('../controllers/dashboard.controller');
const { optionalDateQuery } = require('../utils/schemas');

const router = express.Router();

const querySchema = z.object({
  date: optionalDateQuery,
});

router.get('/', validate({ query: querySchema }), dashboardController.getDashboard);

module.exports = router;
