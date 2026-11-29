CREATE DATABASE IF NOT EXISTS paytrack_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE paytrack_db;

-- PHASE 1: Core approved relational model (MySQL 8.0 / InnoDB).
CREATE TABLE Employee (
  employee_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(60) NOT NULL,
  last_name VARCHAR(60) NOT NULL,
  email VARCHAR(120) NOT NULL UNIQUE,
  phone VARCHAR(20),
  department VARCHAR(80) NOT NULL,
  designation VARCHAR(80) NOT NULL,
  date_of_joining DATE NOT NULL,
  employment_status ENUM('ACTIVE','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE Attendance (
  attendance_id INT AUTO_INCREMENT PRIMARY KEY,
  employee_id INT NOT NULL,
  attendance_date DATE NOT NULL,
  check_in TIME,
  check_out TIME,
  status ENUM('PRESENT','ABSENT','HALF_DAY','LEAVE') NOT NULL,
  late_minutes INT NOT NULL DEFAULT 0,
  remarks VARCHAR(255),
  CONSTRAINT fk_attendance_employee FOREIGN KEY (employee_id)
    REFERENCES Employee(employee_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT uq_attendance_employee_date UNIQUE (employee_id, attendance_date),
  CONSTRAINT chk_attendance_late CHECK (late_minutes >= 0),
  CONSTRAINT chk_attendance_times CHECK (check_out IS NULL OR check_in IS NULL OR check_out > check_in)
) ENGINE=InnoDB;

CREATE TABLE `Leave` (
  leave_id INT AUTO_INCREMENT PRIMARY KEY,
  employee_id INT NOT NULL,
  leave_type ENUM('CASUAL','SICK','EARNED','UNPAID') NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  reason VARCHAR(255),
  status ENUM('PENDING','APPROVED','REJECTED') NOT NULL DEFAULT 'PENDING',
  applied_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_leave_employee FOREIGN KEY (employee_id)
    REFERENCES Employee(employee_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_leave_dates CHECK (end_date >= start_date)
) ENGINE=InnoDB;

CREATE TABLE Salary (
  salary_id INT AUTO_INCREMENT PRIMARY KEY,
  employee_id INT NOT NULL,
  basic_salary DECIMAL(12,2) NOT NULL,
  hra DECIMAL(12,2) NOT NULL DEFAULT 0,
  other_allowances DECIMAL(12,2) NOT NULL DEFAULT 0,
  effective_from DATE NOT NULL,
  effective_to DATE,
  CONSTRAINT fk_salary_employee FOREIGN KEY (employee_id)
    REFERENCES Employee(employee_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT uq_salary_employee_start UNIQUE (employee_id, effective_from),
  CONSTRAINT uq_salary_id_employee UNIQUE (salary_id, employee_id),
  CONSTRAINT chk_salary_nonnegative CHECK (basic_salary >= 0 AND hra >= 0 AND other_allowances >= 0),
  CONSTRAINT chk_salary_effective_dates CHECK (effective_to IS NULL OR effective_to >= effective_from)
) ENGINE=InnoDB;

CREATE TABLE Payroll (
  payroll_id INT AUTO_INCREMENT PRIMARY KEY,
  employee_id INT NOT NULL,
  salary_id INT NOT NULL,
  payroll_month DATE NOT NULL,
  working_days INT NOT NULL,
  present_days DECIMAL(5,2) NOT NULL,
  gross_pay DECIMAL(12,2) NOT NULL,
  tax_deduction DECIMAL(12,2) NOT NULL DEFAULT 0,
  other_deductions DECIMAL(12,2) NOT NULL DEFAULT 0,
  net_pay DECIMAL(12,2) NOT NULL,
  generated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_payroll_employee FOREIGN KEY (employee_id)
    REFERENCES Employee(employee_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_payroll_salary_employee FOREIGN KEY (salary_id, employee_id)
    REFERENCES Salary(salary_id, employee_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT uq_payroll_employee_month UNIQUE (employee_id, payroll_month),
  CONSTRAINT chk_payroll_days CHECK (working_days > 0 AND present_days >= 0 AND present_days <= working_days),
  CONSTRAINT chk_payroll_amounts CHECK (gross_pay >= 0 AND tax_deduction >= 0 AND other_deductions >= 0 AND net_pay >= 0)
) ENGINE=InnoDB;

-- Phase 4 authentication extension; does not alter the five core business tables.
CREATE TABLE UserAccount (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  employee_id INT NULL UNIQUE,
  email VARCHAR(120) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('HR_ADMIN','EMPLOYEE') NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_user_employee FOREIGN KEY (employee_id)
    REFERENCES Employee(employee_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_user_role_link CHECK (
    (role='HR_ADMIN' AND employee_id IS NULL) OR
    (role='EMPLOYEE' AND employee_id IS NOT NULL)
  )
) ENGINE=InnoDB;
