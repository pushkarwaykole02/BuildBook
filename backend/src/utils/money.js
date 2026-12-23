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
 * Calculate wage earned in paise for one attendance status using BigInt arithmetic.
 */
function calcAttendanceWagePaise(status, dailyWagePaise) {
  const wage = BigInt(dailyWagePaise);
  if (status === 'PRESENT') return wage;
  if (status === 'HALF_DAY') return wage / 2n;
  return 0n;
}

module.exports = {
  toNumber,
  calcAttendanceWagePaise,
};
