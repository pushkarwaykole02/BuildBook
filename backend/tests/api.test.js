process.env.NODE_ENV = 'test';
process.env.JWT_SECRET = 'test-secret-for-buildbook-unit-tests';

const test = require('node:test');
const assert = require('node:assert/strict');
const bcrypt = require('bcrypt');

const prisma = require('../src/config/prisma');
const app = require('../src/app');
const { parseDateOnly, formatDateOnly, getMonthRange } = require('../src/utils/dates');
const { calcAttendanceWagePaise, toNumber } = require('../src/utils/money');
const { computeWorkerStatementData } = require('../src/services/worker.service');
const { computeProfitReportData } = require('../src/services/report.service');

async function startTestServer() {
  return new Promise((resolve) => {
    const server = app.listen(0, '127.0.0.1', () => {
      const { port } = server.address();
      resolve({ server, baseUrl: `http://127.0.0.1:${port}` });
    });
  });
}

test('date and money utilities handle integer paise and calendar dates accurately', () => {
  const dt = parseDateOnly('2026-12-19');
  assert.equal(formatDateOnly(dt), '2026-12-19');

  assert.throws(() => parseDateOnly('2026-02-30'), /Invalid calendar date/);
  assert.throws(() => parseDateOnly('19-12-2026'), /Invalid date format/);

  const range = getMonthRange('2026-02');
  assert.equal(range.startStr, '2026-02-01');
  assert.equal(range.endStr, '2026-02-28');

  // ₹850 = 85000 paise, ₹900 = 90000 paise
  assert.equal(toNumber(calcAttendanceWagePaise(1, 85000n)), 85000);
  assert.equal(toNumber(calcAttendanceWagePaise(0.5, 85000n)), 42500);
  assert.equal(toNumber(calcAttendanceWagePaise(1.5, 90000n)), 135000);
  assert.equal(toNumber(calcAttendanceWagePaise(2, 90000n)), 180000);
  assert.equal(toNumber(calcAttendanceWagePaise(3, 90000n)), 270000);
  assert.equal(toNumber(calcAttendanceWagePaise(0, 85000n)), 0);
});

test('worker statement computes month earnings, absent dates, advance carry-forward, and zeroing salary', () => {
  const worker = {
    id: 1,
    name: 'Raju Mistri',
    phone: '9811001101',
    role: 'Mason',
    dailyWage: 100000n, // ₹1,000/day
    isActive: true,
    createdAt: new Date(),
    updatedAt: new Date(),
  };

  // March: 1 full + 1 day of 1.5 + 1 half-day (0.5) + 1 absent (0) -> 3.0 days = ₹3,000; advance ₹4,000 -> -₹1,000 advance given
  // April: 3 full days (₹3,000) -> with -₹1,000 carried forward, remaining = ₹2,000 to pay
  const attendances = [
    { id: 1, workerId: 1, siteId: 1, date: parseDateOnly('2026-03-01'), dayValue: 1, site: { clientName: 'Site A' } },
    { id: 2, workerId: 1, siteId: 1, date: parseDateOnly('2026-03-02'), dayValue: 1.5, site: { clientName: 'Site A' } },
    { id: 3, workerId: 1, siteId: 1, date: parseDateOnly('2026-03-03'), dayValue: 0.5, site: { clientName: 'Site A' } },
    { id: 4, workerId: 1, siteId: 1, date: parseDateOnly('2026-03-04'), dayValue: 0, site: { clientName: 'Site A' } },
    { id: 5, workerId: 1, siteId: 1, date: parseDateOnly('2026-04-01'), dayValue: 1, site: { clientName: 'Site A' } },
    { id: 6, workerId: 1, siteId: 1, date: parseDateOnly('2026-04-02'), dayValue: 1, site: { clientName: 'Site A' } },
    { id: 7, workerId: 1, siteId: 1, date: parseDateOnly('2026-04-03'), dayValue: 1, site: { clientName: 'Site A' } },
  ];

  const payments = [
    {
      id: 10,
      workerId: 1,
      siteId: 1,
      amount: 400000n, // ₹4,000
      date: parseDateOnly('2026-03-05'),
      type: 'ADVANCE',
      mode: 'CASH',
      note: 'Medical advance',
      site: { clientName: 'Site A' },
    },
  ];

  const marchStatement = computeWorkerStatementData({
    worker,
    month: '2026-03',
    attendances,
    payments,
  });

  assert.equal(marchStatement.presentDays, 2);
  assert.equal(marchStatement.halfDays, 2);
  assert.equal(marchStatement.absentDays, 1);
  assert.deepEqual(marchStatement.absentDates, ['2026-03-04']);
  assert.equal(marchStatement.totalDaysWorked, 3);
  assert.equal(marchStatement.earnedPaise, 300000);
  assert.equal(marchStatement.totalPaidPaise, 400000);
  assert.equal(marchStatement.remainingPaise, -100000);
  assert.equal(marchStatement.isAdvanceGiven, true);
  assert.equal(marchStatement.advanceGivenPaise, 100000);
  assert.equal(marchStatement.salaryToPayPaise, 0);

  const aprilStatementBeforeSalary = computeWorkerStatementData({
    worker,
    month: '2026-04',
    attendances,
    payments,
  });

  assert.equal(aprilStatementBeforeSalary.openingBalancePaise, -100000);
  assert.equal(aprilStatementBeforeSalary.carryForwardAdvancePaise, 100000);
  assert.equal(aprilStatementBeforeSalary.earnedPaise, 300000);
  assert.equal(aprilStatementBeforeSalary.remainingPaise, 200000);
  assert.equal(aprilStatementBeforeSalary.isAdvanceGiven, false);
  assert.equal(aprilStatementBeforeSalary.salaryToPayPaise, 200000);

  // Recording a salary payment of ₹2,000 brings April balance to zero
  const paymentsAfterSalary = [
    ...payments,
    {
      id: 11,
      workerId: 1,
      siteId: 1,
      amount: 200000n,
      date: parseDateOnly('2026-04-30'),
      type: 'SALARY',
      mode: 'UPI',
      note: 'April settlement',
      site: { clientName: 'Site A' },
    },
  ];

  const aprilSettled = computeWorkerStatementData({
    worker,
    month: '2026-04',
    attendances,
    payments: paymentsAfterSalary,
  });

  assert.equal(aprilSettled.remainingPaise, 0);
  assert.equal(aprilSettled.salaryToPayPaise, 0);
  assert.equal(aprilSettled.advanceGivenPaise, 0);
});

test('profit report computes site actual/expected profit, balances, and date filtering', () => {
  const sites = [
    {
      id: 1,
      clientName: 'Suresh Kulkarni',
      address: 'Kothrud',
      status: 'ONGOING',
      contractAmount: 40000000n, // ₹4,00,000
      clientPayments: [
        { amount: 15000000n, date: parseDateOnly('2026-11-10') }, // ₹1,50,000
        { amount: 10000000n, date: parseDateOnly('2026-12-05') }, // ₹1,00,000
      ],
      attendances: [
        { date: parseDateOnly('2026-11-15'), dayValue: 1, worker: { dailyWage: 100000n } },
        { date: parseDateOnly('2026-12-02'), dayValue: 1.5, worker: { dailyWage: 100000n } },
      ],
      expenses: [
        { amount: 2500000n, date: parseDateOnly('2026-12-03') }, // ₹25,000
      ],
    },
  ];

  const decReport = computeProfitReportData(sites, {
    from: '2026-12-01',
    to: '2026-12-31',
  });

  assert.equal(decReport.sites.length, 1);
  const s = decReport.sites[0];
  assert.equal(s.receivedPaise, 10000000); // ₹1,00,000 in Dec
  assert.equal(s.wagesPaise, 150000); // ₹1,500 in Dec (1.5 x ₹1,000)
  assert.equal(s.expensesPaise, 2500000); // ₹25,000 in Dec
  assert.equal(s.actualProfitPaise, 7350000); // 100000 - (1500 + 25000) = ₹73,500
  // Lifetime balance & expected profit
  assert.equal(s.balancePaise, 15000000); // 400000 - 250000 = ₹1,50,000
  assert.equal(s.expectedProfitPaise, 37250000); // 400000 - (2500 + 25000) = ₹3,72,500
  assert.equal(decReport.overallActualProfitPaise, 7350000);
});

test('HTTP endpoints: health check, JWT protection, login, and validation', async (t) => {
  const { server, baseUrl } = await startTestServer();
  t.after(() => server.close());

  // 1. Health check (public)
  const healthRes = await fetch(`${baseUrl}/health`);
  assert.equal(healthRes.status, 200);
  const healthJson = await healthRes.json();
  assert.equal(healthJson.status, 'ok');

  // 2. Protected route without token -> 401
  const unauthRes = await fetch(`${baseUrl}/api/sites`);
  assert.equal(unauthRes.status, 401);

  // 3. Invalid login payload -> 400 validation error
  const badLoginRes = await fetch(`${baseUrl}/api/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ identifier: 'owner', pin: '12' }),
  });
  assert.equal(badLoginRes.status, 400);
  const badLoginJson = await badLoginRes.json();
  assert.equal(badLoginJson.error.code, 'VALIDATION_ERROR');

  // 4. Mock prisma.user.findFirst & findUnique to test login + JWT flow
  const pinHash = await bcrypt.hash('1234', 4);
  const origFindFirst = prisma.user.findFirst;
  const origFindUnique = prisma.user.findUnique;
  t.after(() => {
    prisma.user.findFirst = origFindFirst;
    prisma.user.findUnique = origFindUnique;
  });

  const fakeUser = {
    id: 1,
    name: 'Ramesh Patil',
    phone: '9876543210',
    username: 'owner',
    pinHash,
  };
  prisma.user.findFirst = async () => fakeUser;
  prisma.user.findUnique = async () => fakeUser;

  // Wrong PIN -> 401
  const wrongPinRes = await fetch(`${baseUrl}/api/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ identifier: 'owner', pin: '9999' }),
  });
  assert.equal(wrongPinRes.status, 401);

  // Correct PIN -> 200 + JWT
  const loginRes = await fetch(`${baseUrl}/api/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ identifier: '9876543210', pin: '1234' }),
  });
  assert.equal(loginRes.status, 200);
  const loginJson = await loginRes.json();
  assert.ok(loginJson.token);
  assert.equal(loginJson.user.name, 'Ramesh Patil');

  // Access /api/auth/me with JWT
  const meRes = await fetch(`${baseUrl}/api/auth/me`, {
    headers: { Authorization: `Bearer ${loginJson.token}` },
  });
  assert.equal(meRes.status, 200);
  const meJson = await meRes.json();
  assert.equal(meJson.user.phone, '9876543210');

  // Protected route validation error with valid JWT
  const invalidSiteRes = await fetch(`${baseUrl}/api/sites`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${loginJson.token}`,
    },
    body: JSON.stringify({ clientName: '' }),
  });
  assert.equal(invalidSiteRes.status, 400);
  const invalidSiteJson = await invalidSiteRes.json();
  assert.equal(invalidSiteJson.error.code, 'VALIDATION_ERROR');

  // Attendance bulk validation rejects out-of-range or non-0.5-step dayValue
  const invalidAttStepRes = await fetch(`${baseUrl}/api/attendance/bulk`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${loginJson.token}`,
    },
    body: JSON.stringify({
      date: '2026-12-23',
      entries: [{ workerId: 1, siteId: 1, dayValue: 1.3 }],
    }),
  });
  assert.equal(invalidAttStepRes.status, 400);

  const invalidAttMaxRes = await fetch(`${baseUrl}/api/attendance/bulk`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${loginJson.token}`,
    },
    body: JSON.stringify({
      date: '2026-12-23',
      entries: [{ workerId: 1, siteId: 1, dayValue: 3.5 }],
    }),
  });
  assert.equal(invalidAttMaxRes.status, 400);
});
