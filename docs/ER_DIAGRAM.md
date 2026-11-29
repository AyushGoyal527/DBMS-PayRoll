# Phase 1 — ER Diagram and Cardinalities

```mermaid
erDiagram
    EMPLOYEE ||--o{ ATTENDANCE : records
    EMPLOYEE ||--o{ LEAVE : requests
    EMPLOYEE ||--o{ SALARY : assigned
    EMPLOYEE ||--o{ PAYROLL : receives
    SALARY ||--o{ PAYROLL : basis_for
    EMPLOYEE {
      int employee_id PK
      varchar email UK
      varchar first_name
      varchar last_name
    }
    ATTENDANCE {
      int attendance_id PK
      int employee_id FK
      date attendance_date
    }
    LEAVE {
      int leave_id PK
      int employee_id FK
      date start_date
      date end_date
    }
    SALARY {
      int salary_id PK
      int employee_id FK
      decimal basic_salary
      date effective_from
    }
    PAYROLL {
      int payroll_id PK
      int employee_id FK
      int salary_id FK
      date payroll_month
      decimal net_pay
    }
```

**Cardinalities:** one Employee may have many Attendance rows, Leave requests, Salary history rows and Payroll rows. Each of those rows belongs to exactly one Employee. One Salary record may be referenced by many Payroll rows over different months. Payroll references Salary through `(salary_id, employee_id)` to guarantee that the salary belongs to the same employee.

The authentication extension `UserAccount` is introduced only for Phase 4/5 access control; it is not a replacement for any core entity.
