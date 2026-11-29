# Phase 1 — Relational Schema, Keys and 3NF

## Final relational schema
- **Employee**(`employee_id` PK, first_name, last_name, email UNIQUE, phone, department, designation, date_of_joining, employment_status, created_at)
- **Attendance**(`attendance_id` PK, `employee_id` FK → Employee, attendance_date, check_in, check_out, status, late_minutes, remarks; UNIQUE(employee_id, attendance_date))
- **Leave**(`leave_id` PK, `employee_id` FK → Employee, leave_type, start_date, end_date, reason, status, applied_at)
- **Salary**(`salary_id` PK, `employee_id` FK → Employee, basic_salary, hra, other_allowances, effective_from, effective_to; UNIQUE(employee_id,effective_from); UNIQUE(salary_id,employee_id))
- **Payroll**(`payroll_id` PK, `employee_id` FK → Employee, `salary_id` composite FK → Salary(salary_id,employee_id), payroll_month, working_days, present_days, gross_pay, tax_deduction, other_deductions, net_pay, generated_at; UNIQUE(employee_id,payroll_month))

## Normalization
**1NF:** every attribute contains one atomic value; repeating attendance days, leave periods, salary history and payroll months are represented as separate rows, not comma-separated lists.

**2NF:** all core tables use a single-column primary key. Non-key attributes depend on the whole key. The additional unique business keys (employee/date, employee/effective-from, employee/month) prevent duplicate facts at their natural grain.

**3NF:** employee contact/department facts are stored only in Employee; daily attendance facts only in Attendance; leave-request facts only in Leave; salary-rate history only in Salary; month-specific calculated pay only in Payroll. No non-key attribute in one entity is used to describe another entity. Payroll stores the salary_id used for the calculation and its calculated monetary snapshot, while the composite FK enforces employee ownership.

## Integrity rules
- Employee email is unique; attendance is unique per employee/date.
- Leave end date cannot precede start date; approved leave periods cannot overlap for the same employee (trigger).
- Salary components and payroll amounts cannot be negative; salary effective dates must be valid.
- Payroll has one row per employee/month and present_days cannot exceed working_days.
- Payroll's composite FK prevents cross-employee salary references.
