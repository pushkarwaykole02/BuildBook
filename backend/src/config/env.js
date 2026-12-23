const dotenv = require('dotenv');

dotenv.config();

const NODE_ENV = process.env.NODE_ENV || 'development';

if (NODE_ENV !== 'test') {
  if (!process.env.DATABASE_URL) {
    console.warn('Warning: DATABASE_URL is not set in environment.');
  }
  if (!process.env.JWT_SECRET) {
    console.warn('Warning: JWT_SECRET is not set in environment.');
  }
}

const env = {
  nodeEnv: NODE_ENV,
  port: parseInt(process.env.PORT || '4000', 10),
  databaseUrl: process.env.DATABASE_URL || '',
  jwtSecret: process.env.JWT_SECRET || (NODE_ENV === 'test' ? 'test-jwt-secret-key' : ''),
  jwtExpiresIn: process.env.JWT_EXPIRES_IN || '30d',
  corsOrigin: process.env.CORS_ORIGIN || '*',
};

module.exports = env;
