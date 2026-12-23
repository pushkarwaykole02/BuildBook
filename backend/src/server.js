const env = require('./config/env');
const prisma = require('./config/prisma');
const app = require('./app');

if (!env.databaseUrl) {
  console.error('Error: DATABASE_URL is required in .env');
  process.exit(1);
}

if (!env.jwtSecret) {
  console.error('Error: JWT_SECRET is required in .env');
  process.exit(1);
}

const server = app.listen(env.port, '0.0.0.0', () => {
  console.log(`BuildBook API listening on port ${env.port} (${env.nodeEnv})`);
});

async function shutdown(signal) {
  console.log(`${signal} received, shutting down gracefully...`);
  server.close(async () => {
    await prisma.$disconnect();
    process.exit(0);
  });
}

process.on('SIGINT', () => shutdown('SIGINT'));
process.on('SIGTERM', () => shutdown('SIGTERM'));
