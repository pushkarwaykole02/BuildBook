const jwt = require('jsonwebtoken');
const env = require('../config/env');
const { AppError } = require('./errorHandler');

function requireAuth(req, _res, next) {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return next(new AppError(401, 'Authentication required. Please log in.', 'UNAUTHORIZED'));
  }

  const token = authHeader.slice(7).trim();
  if (!token) {
    return next(new AppError(401, 'Authentication token is missing.', 'UNAUTHORIZED'));
  }

  if (!env.jwtSecret) {
    return next(new AppError(500, 'Server JWT configuration is missing.', 'CONFIG_ERROR'));
  }

  try {
    const payload = jwt.verify(token, env.jwtSecret);
    req.user = {
      id: payload.sub,
      name: payload.name,
      phone: payload.phone,
      username: payload.username,
    };
    return next();
  } catch (err) {
    if (err.name === 'TokenExpiredError') {
      return next(new AppError(401, 'Session expired. Please log in again.', 'TOKEN_EXPIRED'));
    }
    return next(new AppError(401, 'Invalid authentication token.', 'INVALID_TOKEN'));
  }
}

module.exports = requireAuth;
