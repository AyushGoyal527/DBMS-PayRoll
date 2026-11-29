# Phase 4 — Test Plan and Results Record

Run these tests in MySQL Workbench and the web UI. Record your own screenshot/output after execution; do not mark a test passed until you have run it in your environment.

| ID | Test | Expected result | Evidence |
|---|---|---|---|
| T01 | Insert valid employee and salary via HR form | Both records commit | Employee list |
| T02 | Insert negative basic_salary | CHECK constraint rejects | Workbench error |
| T03 | Insert duplicate employee/date attendance | UNIQUE constraint rejects | Workbench error |
| T04 | Insert attendance during approved leave | Trigger rejects | Workbench error |
| T05 | Approve overlapping leave period | Trigger rejects | Workbench error |
| T06 | Set check_out earlier than check_in | CHECK/trigger rejects | Workbench error |
| T07 | Generate payroll with valid days | Payroll row created/updated | Payslip table |
| T08 | Generate payroll with present_days > working_days | Procedure signals error; transaction rolls back | API error |
| T09 | Employee requests another employee's attendance | API uses session employee_id; other ID is ignored | Browser/API test |
| T10 | Employee opens HR-only employee/late report endpoint | HTTP 403 | Browser/API test |
| T11 | Wrong password | HTTP 401; no session created | Login screen |
| T12 | Payroll update fails mid-transaction | ROLLBACK leaves no partial changes | Workbench/app log |

## Transaction safety
The employee creation flow inserts Employee and Salary inside one transaction. Payroll generation calls `sp_calculate_salary` inside a transaction. Both paths COMMIT only after successful completion and ROLLBACK on exceptions.

## Security notes
The server derives the employee ID from the authenticated session for employee routes. Never trust an employee ID supplied by a browser for self-service access. In production, use HTTPS, a persistent session store, CSRF protection, rate limiting, audit logs, password reset, and dedicated least-privilege database accounts.
