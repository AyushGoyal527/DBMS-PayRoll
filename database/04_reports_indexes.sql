USE paytrack_db;

-- Phase 3 report 1: monthly attendance summary.
SELECT e.employee_id, CONCAT(e.first_name,' ',e.last_name) AS employee,
       DATE_FORMAT(a.attendance_date,'%Y-%m') AS report_month,
       SUM(a.status='PRESENT') AS present_days,
       SUM(a.status='ABSENT') AS absent_days,
       SUM(a.status='HALF_DAY') AS half_days,
       SUM(a.late_minutes>0) AS late_marks,
       SUM(a.late_minutes) AS total_late_minutes
FROM Employee e JOIN Attendance a ON a.employee_id=e.employee_id
WHERE a.attendance_date >= '2026-10-01' AND a.attendance_date < '2027-01-01'
GROUP BY e.employee_id, report_month ORDER BY report_month,e.employee_id;

-- Phase 3 report 2: salary slip.
SELECT e.employee_id, CONCAT(e.first_name,' ',e.last_name) AS employee,
       p.payroll_month,p.working_days,p.present_days,p.gross_pay,
       p.tax_deduction,p.other_deductions,p.net_pay
FROM Payroll p JOIN Employee e ON e.employee_id=p.employee_id
WHERE p.employee_id=1 AND p.payroll_month='2026-11-01';

-- Phase 3 report 3: late marks.
SELECT e.employee_id, CONCAT(e.first_name,' ',e.last_name) AS employee,
       a.attendance_date,a.check_in,a.late_minutes
FROM Attendance a JOIN Employee e ON e.employee_id=a.employee_id
WHERE a.late_minutes>0 AND a.attendance_date BETWEEN '2026-10-01' AND '2026-12-31'
ORDER BY a.attendance_date,e.employee_id;

-- Supporting indexes; unique keys already index employee/date and employee/month.
CREATE INDEX idx_attendance_date_employee ON Attendance(attendance_date,employee_id);
CREATE INDEX idx_attendance_late_date ON Attendance(late_minutes,attendance_date);
CREATE INDEX idx_payroll_month_employee ON Payroll(payroll_month,employee_id);
CREATE INDEX idx_leave_employee_status_dates ON `Leave`(employee_id,status,start_date,end_date);
