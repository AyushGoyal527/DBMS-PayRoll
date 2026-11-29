# PayTrack — Payroll & Attendance Management System
**Course Project | Database Management System | Five-Phase Implementation**

## Abstract
PayTrack is a connected payroll and attendance application designed for a small-to-medium organization. It combines a normalized relational database, stored-program logic, reporting queries, role-based access control, transaction safety and a web interface. The five phases share one stable core schema: Employee, Attendance, Leave, Salary and Payroll.

## Objectives
1. Model workforce and payroll data without unnecessary duplication.
2. Enforce valid attendance, leave, salary and payroll records at database level.
3. Calculate prorated monthly salary and an illustrative tax deduction.
4. Generate attendance, payslip and late-mark reports with indexes.
5. Restrict employee access to their own records while HR/Admin manages the system.
6. Deliver one integrated web application backed by the Phase 1–4 database.

## Phase-wise implementation
### Phase 1 — Data modeling and schema design
Five core entities and their cardinalities are represented in the ER diagram. The schema uses primary keys, foreign keys, unique constraints and checks. Data is normalized through 3NF by separating employee, attendance, leave, salary history and monthly payroll facts.

### Phase 2 — Procedural implementation
DDL creates the schema. `fn_tax_deduction` calculates the demonstration tax amount. `sp_calculate_salary` selects the effective salary, prorates it by present days, calculates tax and saves net pay. Attendance and leave triggers reject invalid times, negative late minutes, attendance during approved leave and overlapping approved leave dates. Seed data provides ten employees across October, November and December 2026.

### Phase 3 — Query and report development
Queries provide monthly attendance summaries, individual salary slips and late-mark details. Indexes support date and employee filters. `05_explain_demo.sql` captures the execution plan before and after a composite index. The optimizer may choose a scan for a small classroom dataset; a larger dataset and EXPLAIN ANALYZE provide a clearer measurable comparison.

### Phase 4 — Security, access control and testing
The application distinguishes HR_ADMIN and EMPLOYEE roles. HR/Admin endpoints manage employees, attendance and payroll. Employee endpoints derive ownership from the authenticated session. Transactions wrap employee-plus-salary creation and payroll generation. The test plan includes valid, invalid, boundary and unauthorized cases.

### Phase 5 — Integration, UI and presentation
A responsive web portal provides sign-in, dashboard, employee list, attendance, payroll/payslip and late-mark report views. The backend connects directly to the same MySQL schema. The README documents setup and demo credentials.

## Salary calculation assumptions
Gross pay = (basic salary + HRA + other allowances) ÷ working days × present days. Tax uses a simplified illustrative monthly slab: 0% up to ₹25,000, 5% on the next ₹25,000 and 10% above ₹50,000. Net pay = gross pay − tax − other deductions, floored at zero. This is an academic formula and is not a substitute for current Indian payroll/statutory tax rules.

## Limitations and future scope
The sample uses weekday-based working-day counts and a simplified tax model. A production system should incorporate official holidays, shifts, overtime, PF/ESI/TDS rules, leave accrual, approval workflows, audit history, multi-factor authentication, CSRF protection, secure session storage, backups and statutory reporting.

## Conclusion
PayTrack demonstrates how a single normalized schema can support database procedures, triggers, optimized reporting, authorization, transaction management and an integrated user interface. The phase dependencies are preserved: later phases build on the same five core tables rather than creating disconnected databases.
