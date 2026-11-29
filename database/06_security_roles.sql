USE paytrack_db;
-- Optional DB-level roles for a local MySQL 8.0 demonstration.
-- The web app uses its own session RBAC too. Create dedicated DB users before
-- running GRANT statements; never use root credentials in a deployed app.
CREATE ROLE IF NOT EXISTS 'paytrack_hr';
CREATE ROLE IF NOT EXISTS 'paytrack_employee';
GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE ON paytrack_db.* TO 'paytrack_hr';
GRANT SELECT ON paytrack_db.Employee TO 'paytrack_employee';
GRANT SELECT ON paytrack_db.Attendance TO 'paytrack_employee';
GRANT SELECT ON paytrack_db.Payroll TO 'paytrack_employee';
GRANT SELECT ON paytrack_db.Salary TO 'paytrack_employee';
-- Note: row-level ownership is enforced in the application API by filtering
-- employee_id from req.session.user.employee_id; MySQL table grants alone
-- cannot restrict rows in standard MySQL.
