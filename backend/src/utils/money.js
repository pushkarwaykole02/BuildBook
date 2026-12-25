/**
 * Convert a BigInt, number, or integer string (in paise) to a safe JS integer.
 */
function toNumber(val) {
  if (val === null || val === undefined) return 0;
  if (typeof val === 'bigint') {
    const num = Number(val);
    if (!Number.isSafeInteger(num)) {
      throw new Error('Money value exceeds safe integer range');
    }
    return num;
  }
  if (typeof val === 'number') {
    return Math.trunc(val);
  }
  return Number(val);
}

/**
 * Normalize a Prisma Decimal / numeric / string dayValue (0..3 in 0.5 steps) to a JS number.
 */
function toDayValue(val) {
  if (val === null || val === undefined) return 0;
  const num = Number(val);
  if (!Number.isFinite(num)) return 0;
  return Math.round(num * 2) / 2;
}

/**
 * Calculate wage earned in paise for one dayValue (0..3 in 0.5 steps) using BigInt arithmetic.
 */
function calcAttendanceWagePaise(dayValue, dailyWagePaise) {
  const halves = BigInt(Math.round(toDayValue(dayValue) * 2));
  const wage = BigInt(dailyWagePaise);
  return (wage * halves) / 2n;
}

module.exports = {
  toNumber,
  toDayValue,
  calcAttendanceWagePaise,
};
