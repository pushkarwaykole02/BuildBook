-- Replace Attendance.status enum with Attendance.dayValue DECIMAL(3,1)
-- Preserves all existing rows and converts:
--   PRESENT -> 1.0, HALF_DAY -> 0.5, ABSENT -> 0.0

ALTER TABLE "Attendance" ADD COLUMN "dayValue" DECIMAL(3,1);

UPDATE "Attendance"
SET "dayValue" = CASE
  WHEN "status"::text = 'PRESENT' THEN 1.0
  WHEN "status"::text = 'HALF_DAY' THEN 0.5
  ELSE 0.0
END;

ALTER TABLE "Attendance" ALTER COLUMN "dayValue" SET NOT NULL;

ALTER TABLE "Attendance" DROP COLUMN "status";

DROP TYPE "AttendanceStatus";
