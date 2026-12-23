const asyncHandler = require('../utils/asyncHandler');
const reportService = require('../services/report.service');

const getProfitReport = asyncHandler(async (req, res) => {
  const report = await reportService.getProfitReport(req.query);
  res.json(report);
});

module.exports = {
  getProfitReport,
};
