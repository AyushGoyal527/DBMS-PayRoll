USE paytrack_db;
-- Run BEFORE creating idx_attendance_date_employee, then create the index,
-- run ANALYZE TABLE, and execute EXPLAIN again to compare.
EXPLAIN
SELECT employee_id, COUNT(*) AS records, SUM(late_minutes>0) AS late_marks
FROM Attendance
WHERE attendance_date >= '2026-10-01' AND attendance_date < '2027-01-01'
GROUP BY employee_id;

CREATE INDEX idx_attendance_date_employee ON Attendance(attendance_date,employee_id);
ANALYZE TABLE Attendance;

EXPLAIN
SELECT employee_id, COUNT(*) AS records, SUM(late_minutes>0) AS late_marks
FROM Attendance
WHERE attendance_date >= '2026-10-01' AND attendance_date < '2027-01-01'
GROUP BY employee_id;

-- Capture both plans in Workbench screenshots. MySQL may choose a table scan
-- on a tiny demo dataset; use EXPLAIN ANALYZE on larger generated data to
-- demonstrate actual timing and rows examined.
