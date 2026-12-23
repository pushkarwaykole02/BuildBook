const DATE_REGEX = /^\d{4}-\d{2}-\d{2}$/;
const MONTH_REGEX = /^\d{4}-\d{2}$/;

function parseDateOnly(dateStr) {
  if (!DATE_REGEX.test(dateStr)) {
    throw new Error(`Invalid date format "${dateStr}". Expected YYYY-MM-DD.`);
  }
  const [y, m, d] = dateStr.split('-').map(Number);
  const dt = new Date(Date.UTC(y, m - 1, d));
  if (
    dt.getUTCFullYear() !== y ||
    dt.getUTCMonth() !== m - 1 ||
    dt.getUTCDate() !== d
  ) {
    throw new Error(`Invalid calendar date "${dateStr}".`);
  }
  return dt;
}

function formatDateOnly(date) {
  if (!date) return null;
  const d = date instanceof Date ? date : new Date(date);
  return d.toISOString().slice(0, 10);
}

function getTodayIstDateString() {
  return new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Asia/Kolkata',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).format(new Date());
}

function getCurrentIstMonthString() {
  return getTodayIstDateString().slice(0, 7);
}

function getMonthRange(monthStr) {
  if (!MONTH_REGEX.test(monthStr)) {
    throw new Error(`Invalid month format "${monthStr}". Expected YYYY-MM.`);
  }
  const [year, month] = monthStr.split('-').map(Number);
  if (month < 1 || month > 12) {
    throw new Error(`Invalid month "${monthStr}".`);
  }
  const startDate = new Date(Date.UTC(year, month - 1, 1));
  const endDate = new Date(Date.UTC(year, month, 0));
  return {
    startDate,
    endDate,
    startStr: formatDateOnly(startDate),
    endStr: formatDateOnly(endDate),
  };
}

module.exports = {
  DATE_REGEX,
  MONTH_REGEX,
  parseDateOnly,
  formatDateOnly,
  getTodayIstDateString,
  getCurrentIstMonthString,
  getMonthRange,
};
