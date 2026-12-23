const asyncHandler = require('../utils/asyncHandler');
const attendanceService = require('../services/attendance.service');

const listAttendance = asyncHandler(async (req, res) => {
  const records = await attendanceService.listAttendance(req.query);
  res.json({ records });
});

const bulkMarkAttendance = asyncHandler(async (req, res) => {
  const result = await attendanceService.bulkMarkAttendance(req.body);
  res.json(result);
});

const deleteAttendance = asyncHandler(async (req, res) => {
  const result = await attendanceService.deleteAttendance(req.params.id);
  res.json(result);
});

module.exports = {
  listAttendance,
  bulkMarkAttendance,
  deleteAttendance,
};
