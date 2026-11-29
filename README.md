# PayTrack — Payroll & Attendance Management System

**Demo organisation:** PayTrack HR Solutions (fictional company name used for this academic project).
A connected MySQL 8.0 + Node.js/Express + HTML/CSS/JS project implementing all five assignment phases.

## Project idea
PayTrack is a small-company HR portal. HR/Admin maintain employee master data, attendance, leave, salary structures and monthly payroll. Employees sign in to see only their own attendance and payslips. It includes an audit-friendly payroll workflow, validation triggers, reports and a responsive dashboard.

## Technology
- Database: MySQL 8.0 (InnoDB, CHECK constraints, stored procedures, triggers, views/indexes)
- Backend: Node.js, Express, mysql2, bcryptjs, express-session
- Frontend: HTML, CSS, vanilla JavaScript
- Security: role checks on every protected API; employee_id is derived from the authenticated session, never trusted from the browser.

## Setup
1. Install MySQL 8.0 and Node.js 18+.
2. Open MySQL Workbench, connect to your local server, and run scripts in this exact order:
   - `database/01_schema.sql`
   - `database/02_routines_triggers.sql`
   - `database/03_seed_data.sql`
   - `database/04_reports_indexes.sql`
3. Copy `.env.example` to `.env` and update DB credentials.
4. In this folder run:
   ```bash
   npm install
   npm start
   ```
5. Open http://localhost:3000

## Demo logins
- HR/Admin: `admin@paytrack.local` / `Admin@123`
- Employee: `emp1@paytrack.local` / `Employee@123`
All demo passwords are for classroom demonstration only. Change them before real use.

## Phase mapping
- Phase 1: `docs/ER_DIAGRAM.md`, `database/01_schema.sql`, `docs/SCHEMA_AND_3NF.md`
- Phase 2: `database/02_routines_triggers.sql`, `database/03_seed_data.sql`
- Phase 3: `database/04_reports_indexes.sql`, `database/05_explain_demo.sql`
- Phase 4: `database/06_security_roles.sql`, backend authorization middleware, `docs/TEST_CASES.md`
- Phase 5: `server.js`, `public/`, `README.md`, screenshots checklist in `docs/DEMO_GUIDE.md`

## Important schema continuity note
The five core tables remain Employee, Attendance, Leave, Salary and Payroll throughout all phases. The Payroll-to-Salary relationship uses the composite foreign key `(salary_id, employee_id)` so payroll cannot accidentally reference another employee's salary record. The `UserAccount` table is an authentication extension for Phase 4/5 and does not replace or alter any of the five core business tables.
