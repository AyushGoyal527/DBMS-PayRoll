# Phase 5 — Demonstration Guide

1. Start MySQL and run database scripts in the README order.
2. Run `npm install`, copy `.env.example` to `.env`, fill DB credentials.
3. Run `node scripts/seed-users.js`, then `npm start`.
4. Sign in as HR/Admin. Show dashboard, employee list, add employee form, attendance, payroll generation and late-mark report.
5. Sign out and sign in as `emp1@paytrack.local`. Show own attendance and payroll. Attempt `/api/employees` and `/api/reports/late` directly; expect HTTP 403.
6. Capture screenshots: login, HR dashboard, employee list, attendance, generated payslip, late report, employee dashboard, employee access-denied result, Workbench ER diagram, EXPLAIN before/after.
7. Explain scaling: add pagination, department-level access, statutory tax rules, shift/holiday calendars, cloud database replicas, queue-based monthly payroll, audit history and monitoring.

## Real-world use cases
- Small and medium businesses can centralize attendance and payroll data.
- HR can reconcile late marks, leave approvals and monthly payroll.
- Employees can independently inspect payslips, reducing repetitive HR queries.
- Salary effective dates support revisions while retaining historical salary records.
