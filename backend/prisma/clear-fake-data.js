require('dotenv').config();
const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient();

async function getCounts() {
  const [
    users,
    sites,
    clientPayments,
    workers,
    attendances,
    workerPayments,
    expenses,
  ] = await Promise.all([
    prisma.user.count(),
    prisma.site.count(),
    prisma.clientPayment.count(),
    prisma.worker.count(),
    prisma.attendance.count(),
    prisma.workerPayment.count(),
    prisma.expense.count(),
  ]);

  return {
    User: users,
    Site: sites,
    ClientPayment: clientPayments,
    Worker: workers,
    Attendance: attendances,
    WorkerPayment: workerPayments,
    Expense: expenses,
  };
}

async function main() {
  console.log('Row counts BEFORE clearing:', await getCounts());

  await prisma.$executeRawUnsafe(
    'TRUNCATE TABLE "Attendance", "ClientPayment", "WorkerPayment", "Expense", "Worker", "Site" RESTART IDENTITY CASCADE;'
  );

  console.log('Row counts AFTER clearing (User kept for login):', await getCounts());
}

main()
  .catch((err) => {
    console.error('Failed to clear sample data:', err);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
