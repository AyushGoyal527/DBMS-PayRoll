USE paytrack_db;
DELIMITER $$

CREATE FUNCTION fn_tax_deduction(p_gross DECIMAL(12,2))
RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN
  -- Illustrative monthly slab for this academic demo, not tax advice:
  -- 0% up to 25,000; 5% on next 25,000; 10% above 50,000.
  DECLARE v_tax DECIMAL(12,2) DEFAULT 0;
  IF p_gross > 50000 THEN
    SET v_tax = 25000 * 0.05 + (p_gross - 50000) * 0.10;
  ELSEIF p_gross > 25000 THEN
    SET v_tax = (p_gross - 25000) * 0.05;
  END IF;
  RETURN ROUND(v_tax,2);
END$$

CREATE PROCEDURE sp_calculate_salary(
  IN p_employee_id INT,
  IN p_month DATE,
  IN p_working_days INT,
  IN p_present_days DECIMAL(5,2),
  IN p_other_deductions DECIMAL(12,2)
)
BEGIN
  DECLARE v_salary_id INT;
  DECLARE v_basic DECIMAL(12,2);
  DECLARE v_hra DECIMAL(12,2);
  DECLARE v_allow DECIMAL(12,2);
  DECLARE v_daily DECIMAL(12,4);
  DECLARE v_gross DECIMAL(12,2);
  DECLARE v_tax DECIMAL(12,2);
  DECLARE v_net DECIMAL(12,2);

  IF p_working_days <= 0 OR p_present_days < 0 OR p_present_days > p_working_days
     OR p_other_deductions < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid payroll input: check days and deductions';
  END IF;

  SELECT salary_id,basic_salary,hra,other_allowances
    INTO v_salary_id,v_basic,v_hra,v_allow
  FROM Salary
  WHERE employee_id=p_employee_id
    AND effective_from <= LAST_DAY(p_month)
    AND (effective_to IS NULL OR effective_to >= p_month)
  ORDER BY effective_from DESC LIMIT 1;

  SET v_daily=(v_basic+v_hra+v_allow)/p_working_days;
  SET v_gross=ROUND(v_daily*p_present_days,2);
  SET v_tax=fn_tax_deduction(v_gross);
  SET v_net=GREATEST(0,ROUND(v_gross-v_tax-p_other_deductions,2));

  INSERT INTO Payroll(employee_id,salary_id,payroll_month,working_days,present_days,
    gross_pay,tax_deduction,other_deductions,net_pay)
  VALUES(p_employee_id,v_salary_id,STR_TO_DATE(DATE_FORMAT(p_month,'%Y-%m-01'),'%Y-%m-%d'),
    p_working_days,p_present_days,v_gross,v_tax,p_other_deductions,v_net)
  ON DUPLICATE KEY UPDATE salary_id=VALUES(salary_id),working_days=VALUES(working_days),
    present_days=VALUES(present_days),gross_pay=VALUES(gross_pay),
    tax_deduction=VALUES(tax_deduction),other_deductions=VALUES(other_deductions),
    net_pay=VALUES(net_pay),generated_at=CURRENT_TIMESTAMP;
END$$

CREATE TRIGGER trg_attendance_validate_insert
BEFORE INSERT ON Attendance FOR EACH ROW
BEGIN
  IF NEW.late_minutes < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Late minutes cannot be negative';
  END IF;
  IF NEW.check_in IS NOT NULL AND NEW.check_out IS NOT NULL AND NEW.check_out <= NEW.check_in THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Check-out must be later than check-in';
  END IF;
  IF EXISTS (SELECT 1 FROM `Leave` l WHERE l.employee_id=NEW.employee_id
      AND l.status='APPROVED' AND NEW.attendance_date BETWEEN l.start_date AND l.end_date) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Attendance conflicts with approved leave';
  END IF;
END$$

CREATE TRIGGER trg_attendance_validate_update
BEFORE UPDATE ON Attendance FOR EACH ROW
BEGIN
  IF NEW.late_minutes < 0 OR
     (NEW.check_in IS NOT NULL AND NEW.check_out IS NOT NULL AND NEW.check_out <= NEW.check_in) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid attendance times or late minutes';
  END IF;
  IF EXISTS (SELECT 1 FROM `Leave` l WHERE l.employee_id=NEW.employee_id
      AND l.status='APPROVED' AND NEW.attendance_date BETWEEN l.start_date AND l.end_date) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Attendance conflicts with approved leave';
  END IF;
END$$

CREATE TRIGGER trg_leave_validate_insert
BEFORE INSERT ON `Leave` FOR EACH ROW
BEGIN
  IF NEW.end_date < NEW.start_date THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Leave end date cannot be before start date';
  END IF;
  IF NEW.status='APPROVED' AND EXISTS (
    SELECT 1 FROM `Leave` l WHERE l.employee_id=NEW.employee_id AND l.status='APPROVED'
      AND NEW.start_date <= l.end_date AND NEW.end_date >= l.start_date
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Overlapping approved leave dates are not allowed';
  END IF;
  IF NEW.status='APPROVED' AND EXISTS (
    SELECT 1 FROM Attendance a WHERE a.employee_id=NEW.employee_id
      AND a.attendance_date BETWEEN NEW.start_date AND NEW.end_date
      AND a.status IN ('PRESENT','HALF_DAY')
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Approved leave conflicts with present attendance';
  END IF;
END$$

CREATE TRIGGER trg_leave_validate_update
BEFORE UPDATE ON `Leave` FOR EACH ROW
BEGIN
  IF NEW.end_date < NEW.start_date THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Leave end date cannot be before start date';
  END IF;
  IF NEW.status='APPROVED' AND EXISTS (
    SELECT 1 FROM `Leave` l WHERE l.employee_id=NEW.employee_id AND l.leave_id<>NEW.leave_id
      AND l.status='APPROVED' AND NEW.start_date <= l.end_date AND NEW.end_date >= l.start_date
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Overlapping approved leave dates are not allowed';
  END IF;
  IF NEW.status='APPROVED' AND EXISTS (
    SELECT 1 FROM Attendance a WHERE a.employee_id=NEW.employee_id
      AND a.attendance_date BETWEEN NEW.start_date AND NEW.end_date
      AND a.status IN ('PRESENT','HALF_DAY')
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Approved leave conflicts with present attendance';
  END IF;
END$$
DELIMITER ;
