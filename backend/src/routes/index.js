const express = require('express');
const rateLimit = require('express-rate-limit');
const requireAuth = require('../middleware/auth');

const authRoutes = require('./auth.routes');
const siteRoutes = require('./site.routes');
const clientPaymentRoutes = require('./clientPayment.routes');
const workerRoutes = require('./worker.routes');
const attendanceRoutes = require('./attendance.routes');
const workerPaymentRoutes = require('./workerPayment.routes');
const expenseRoutes = require('./expense.routes');
const dashboardRoutes = require('./dashboard.routes');
const reportRoutes = require('./report.routes');

const router = express.Router();

const loginLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 25,
  standardHeaders: true,
  legacyHeaders: false,
  message: {
    error: {
      code: 'TOO_MANY_REQUESTS',
      message: 'Too many login attempts. Please wait 15 minutes and try again.',
    },
  },
});

function healthHandler(_req, res) {
  res.json({
    status: 'ok',
    service: 'buildbook-api',
    timestamp: new Date().toISOString(),
  });
}

router.get('/health', healthHandler);

// Public login route (with stricter rate limit) + protected auth subroutes
router.use('/auth/login', loginLimiter);
router.use('/auth', authRoutes);

// All other API routes require valid JWT
router.use(requireAuth);

router.use('/sites', siteRoutes);
router.use('/client-payments', clientPaymentRoutes);
router.use('/workers', workerRoutes);
router.use('/attendance', attendanceRoutes);
router.use('/worker-payments', workerPaymentRoutes);
router.use('/expenses', expenseRoutes);
router.use('/dashboard', dashboardRoutes);
router.use('/reports', reportRoutes);

module.exports = {
  apiRoutes: router,
  healthHandler,
};
