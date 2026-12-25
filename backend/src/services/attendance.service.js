const prisma = require('../config/prisma');
const { AppError } = require('../middleware/errorHandler');
const { parseDateOnly, formatDateOnly } = require('../utils/dates');
const { toNumber, toDayValue } = require('../utils/money');

function serializeAttendance(att) {
  return {
    id: att.id,
    workerId: att.workerId,
    siteId: att.siteId,
    date: formatDateOnly(att.date),
    dayValue: toDayValue(att.dayValue),
    worker: att.worker
      ? {
          id: att.worker.id,
          name: att.worker.name,
          role: att.worker.role,
          dailyWagePaise: toNumber(att.worker.dailyWage),
          isActive: att.worker.isActive,
        }
      : undefined,
    site: att.site
      ? {
          id: att.site.id,
          clientName: att.site.clientName,
          address: att.site.address,
        }
      : undefined,
  };
}

async function listAttendance({ date, siteId, workerId, from, to } = {}) {
  const where = {};
  if (siteId) where.siteId = siteId;
  if (workerId) where.workerId = workerId;
  if (date) {
    where.date = parseDateOnly(date);
  } else if (from || to) {
    where.date = {};
    if (from) where.date.gte = parseDateOnly(from);
    if (to) where.date.lte = parseDateOnly(to);
  }

  const records = await prisma.attendance.findMany({
    where,
    include: {
      worker: { select: { id: true, name: true, role: true, dailyWage: true, isActive: true } },
      site: { select: { id: true, clientName: true, address: true } },
    },
    orderBy: [{ date: 'desc' }, { siteId: 'asc' }, { workerId: 'asc' }],
  });

  return records.map(serializeAttendance);
}

async function bulkMarkAttendance({ date, entries }) {
  const targetDate = parseDateOnly(date);

  const workerIds = [...new Set(entries.map((e) => e.workerId))];
  const siteIds = [...new Set(entries.map((e) => e.siteId))];

  const [workers, sites] = await Promise.all([
    prisma.worker.findMany({ where: { id: { in: workerIds } }, select: { id: true } }),
    prisma.site.findMany({ where: { id: { in: siteIds } }, select: { id: true } }),
  ]);

  const foundWorkerIds = new Set(workers.map((w) => w.id));
  const missingWorker = workerIds.find((id) => !foundWorkerIds.has(id));
  if (missingWorker !== undefined) {
    throw new AppError(404, `Worker with id ${missingWorker} not found.`, 'NOT_FOUND');
  }

  const foundSiteIds = new Set(sites.map((s) => s.id));
  const missingSite = siteIds.find((id) => !foundSiteIds.has(id));
  if (missingSite !== undefined) {
    throw new AppError(404, `Site with id ${missingSite} not found.`, 'NOT_FOUND');
  }

  // Deduplicate by workerId in case the payload sends duplicates (last entry wins)
  const deduped = new Map();
  for (const entry of entries) {
    deduped.set(entry.workerId, entry);
  }
  const uniqueEntries = Array.from(deduped.values());

  const results = await prisma.$transaction(
    uniqueEntries.map((entry) =>
      prisma.attendance.upsert({
        where: {
          workerId_date: {
            workerId: entry.workerId,
            date: targetDate,
          },
        },
        update: {
          siteId: entry.siteId,
          dayValue: entry.dayValue,
        },
        create: {
          workerId: entry.workerId,
          siteId: entry.siteId,
          date: targetDate,
          dayValue: entry.dayValue,
        },
        include: {
          worker: { select: { id: true, name: true, role: true, dailyWage: true, isActive: true } },
          site: { select: { id: true, clientName: true, address: true } },
        },
      })
    )
  );

  return {
    date,
    count: results.length,
    records: results.map(serializeAttendance),
  };
}

async function deleteAttendance(id) {
  const existing = await prisma.attendance.findUnique({ where: { id } });
  if (!existing) {
    throw new AppError(404, 'Attendance record not found.', 'NOT_FOUND');
  }
  await prisma.attendance.delete({ where: { id } });
  return { deleted: true, id };
}

module.exports = {
  listAttendance,
  bulkMarkAttendance,
  deleteAttendance,
};
