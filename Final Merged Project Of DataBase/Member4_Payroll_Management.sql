USE peoplepay;

CREATE TABLE IF NOT EXISTS Employee_History (
    history_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT NOT NULL,
    department_id INT NOT NULL,
    designation_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,

    FOREIGN KEY (employee_id)
        REFERENCES Employee(employee_id),

    FOREIGN KEY (department_id)
        REFERENCES Department(department_id),

    FOREIGN KEY (designation_id)
        REFERENCES Designation(designation_id)
) ENGINE=InnoDB;

INSERT INTO Employee_History
(employee_id, department_id, designation_id, start_date, end_date)
SELECT
    employee_id,
    department_id,
    designation_id,
    joining_date,
    NULL
FROM Employee;

SHOW TABLES;

SELECT * FROM Employee_History;

USE peoplepay;

CREATE TABLE IF NOT EXISTS Salary_Structure (
    salary_structure_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT NOT NULL UNIQUE,
    basic_salary DECIMAL(12,2) NOT NULL,
    hra DECIMAL(12,2) DEFAULT 0,
    travel_allowance DECIMAL(12,2) DEFAULT 0,
    other_allowance DECIMAL(12,2) DEFAULT 0,
    pf_deduction DECIMAL(12,2) DEFAULT 0,
    tax_deduction DECIMAL(12,2) DEFAULT 0,

    FOREIGN KEY (employee_id)
        REFERENCES Employee(employee_id),

    CHECK (basic_salary>=0),
    CHECK (hra>=0),
    CHECK (travel_allowance>=0),
    CHECK (other_allowance>=0),
    CHECK (pf_deduction>=0),
    CHECK (tax_deduction>=0)
);

CREATE TABLE IF NOT EXISTS Salary_Component (
    component_id INT AUTO_INCREMENT PRIMARY KEY,
    component_name VARCHAR(100) NOT NULL UNIQUE,
    component_type ENUM(
        'earning','deduction'
    ) NOT NULL
);

INSERT INTO Salary_Component
(component_name, component_type)
VALUES
('Basic Salary','earning'),
('HRA','earning'),
('Travel Allowance','earning'),
('Other Allowance','earning'),
('Provident Fund','deduction'),
('Tax Deduction','deduction');

INSERT INTO Salary_Structure
(employee_id,basic_salary,hra,travel_allowance,
 other_allowance,pf_deduction,tax_deduction)
VALUES
(1,40000,8000,2000,1000,2000,1500),
(2,35000,7000,1500,1000,1800,1200),
(3,45000,9000,2500,1500,2200,2000),
(4,30000,6000,1500,1000,1500,1000),
(5,25000,5000,1000,500,1200,800),
(6,32000,6400,1500,800,1600,1000),
(7,28000,5600,1000,500,1400,900),
(8,30000,6000,1500,1000,1500,1000),
(9,27000,5400,1200,800,1300,900),
(10,25000,5000,1000,500,1200,800),
(11,38000,7600,2000,1000,1900,1400);

SELECT * FROM Salary_Structure;

SELECT * FROM Salary_Component;

USE peoplepay;

-- 1. Calculate gross salary
SELECT
    employee_id,
    basic_salary + hra + travel_allowance + other_allowance AS gross_salary
FROM Salary_Structure;

-- 2. Calculate total deductions
SELECT
    employee_id,
    pf_deduction + tax_deduction AS total_deductions
FROM Salary_Structure;

-- 3. Calculate net salary
SELECT
    employee_id,
    (basic_salary + hra + travel_allowance + other_allowance)
    - (pf_deduction + tax_deduction) AS net_salary
FROM Salary_Structure;

USE peoplepay;

CREATE OR REPLACE VIEW Employee_Salary_View AS
SELECT
    e.employee_id,
    e.employee_code,
    e.first_name,
    e.last_name,
    d.department_name,
    s.basic_salary,
    s.hra,
    s.travel_allowance,
    s.other_allowance,
    s.pf_deduction,
    s.tax_deduction
FROM Employee e
JOIN Department d
    ON e.department_id = d.department_id
JOIN Salary_Structure s
    ON e.employee_id = s.employee_id;
    
    SELECT * FROM Employee_Salary_View;
    
    CREATE OR REPLACE VIEW Salary_Basic_View AS
SELECT employee_id, basic_salary
FROM Salary_Structure;

SELECT * FROM Salary_Basic_View;

UPDATE Salary_Basic_View
SET basic_salary = 41000
WHERE employee_id = 1;

SELECT * FROM Salary_Basic_View
WHERE employee_id = 1;

CREATE OR REPLACE VIEW Temp_Salary_View AS
SELECT employee_id, basic_salary
FROM Salary_Structure;

DROP VIEW Temp_Salary_View;

USE peoplepay;

CREATE INDEX idx_salary_basic
ON Salary_Structure(basic_salary);

CREATE INDEX idx_salary_employee
ON Salary_Structure(employee_id, basic_salary);

USE peoplepay;
SHOW INDEX FROM Salary_Structure;
SHOW INDEX FROM Salary_Component;

USE peoplepay;

CREATE TABLE Hash_Demo (
    id INT NOT NULL,
    employee_name VARCHAR(100),
    INDEX (id) USING HASH
) ENGINE = MEMORY;

INSERT INTO Hash_Demo
VALUES
(1, 'Aarav'),
(2, 'Priya'),
(3, 'Rahul');

SELECT * FROM Hash_Demo WHERE id = 1;

DROP TABLE Hash_Demo;

USE peoplepay;

EXPLAIN
SELECT *
FROM Salary_Structure
WHERE employee_id = 1
AND basic_salary = 41000;

USE peoplepay;

SELECT * FROM Salary_Structure;

SELECT * FROM Salary_Component;

SELECT * FROM Employee_Salary_View;

SHOW INDEX FROM Salary_Structure;

USE peoplepay;

CREATE TABLE IF NOT EXISTS Payroll (
    payroll_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT NOT NULL,
    payroll_month INT NOT NULL,
    payroll_year INT NOT NULL,
    gross_salary DECIMAL(12,2) NOT NULL,
    total_deductions DECIMAL(12,2) NOT NULL,
    net_salary DECIMAL(12,2) NOT NULL,
    payroll_status ENUM('pending','processed','paid')
        DEFAULT 'pending',

    FOREIGN KEY (employee_id)
        REFERENCES Employee(employee_id),

    UNIQUE (employee_id, payroll_month, payroll_year)
);

CREATE TABLE IF NOT EXISTS Payslip (
    payslip_id INT AUTO_INCREMENT PRIMARY KEY,
    payroll_id INT NOT NULL UNIQUE,
    generated_date DATE DEFAULT (CURRENT_DATE),

    FOREIGN KEY (payroll_id)
        REFERENCES Payroll(payroll_id)
);

CREATE TABLE IF NOT EXISTS Payment (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    payroll_id INT NOT NULL UNIQUE,
    payment_date DATE,
    payment_method VARCHAR(50),
    payment_status ENUM('pending','completed','failed')
        DEFAULT 'pending',

    FOREIGN KEY (payroll_id)
        REFERENCES Payroll(payroll_id)
);

SHOW TABLES;

DESCRIBE Payroll;
DESCRIBE Payslip;
DESCRIBE Payment;

USE peoplepay;

SET @basic = 40000;
SET @hra = 8000;
SET @allowance = 3000;
SET @deduction = 3500;

SELECT
    @basic AS Basic_Salary,
    @hra AS HRA,
    @allowance AS Allowance,
    @deduction AS Deduction;
    
    DELIMITER //

CREATE PROCEDURE Check_Salary(IN salary DECIMAL(12,2))
BEGIN
    IF salary >= 40000 THEN
        SELECT 'High Salary' AS Salary_Category;
    ELSE
        SELECT 'Regular Salary' AS Salary_Category;
    END IF;
END //

DELIMITER ;

CALL Check_Salary(45000);

SELECT
    employee_id,
    basic_salary,
    CASE
        WHEN basic_salary >= 40000 THEN 'High Salary'
        ELSE 'Regular Salary'
    END AS Salary_Category
FROM Salary_Structure;

USE peoplepay;

DELIMITER //

CREATE PROCEDURE While_Demo()
BEGIN
    DECLARE counter INT DEFAULT 1;

    WHILE counter <= 5 DO
        SELECT counter AS number;
        SET counter = counter + 1;
    END WHILE;
END //

DELIMITER ;

CALL While_Demo();

DELIMITER //

CREATE PROCEDURE Loop_Demo()
BEGIN
    DECLARE counter INT DEFAULT 1;

    my_loop: LOOP
        SELECT counter AS number;

        SET counter = counter + 1;

        IF counter > 3 THEN
            LEAVE my_loop;
        END IF;
    END LOOP;
END //

DELIMITER ;

CALL Loop_Demo();


USE peoplepay;

CALL While_Demo();

SHOW PROCEDURE STATUS
WHERE Db = 'peoplepay';

USE peoplepay;

DROP FUNCTION IF EXISTS Calculate_Gross_Salary;

DELIMITER //

CREATE FUNCTION Calculate_Gross_Salary(
    basic DECIMAL(12,2),
    hra DECIMAL(12,2),
    allowance DECIMAL(12,2)
)
RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN
    RETURN basic + hra + allowance;
END //

DELIMITER ;

SELECT Calculate_Gross_Salary(40000, 8000, 3000)
AS gross_salary;


DELIMITER //

CREATE FUNCTION Calculate_Gross_Salary(
    basic DECIMAL(12,2),
    hra DECIMAL(12,2),
    allowance DECIMAL(12,2)
)
RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN
    RETURN basic + hra + allowance;
END //

DELIMITER ;

SELECT Calculate_Gross_Salary(40000, 8000, 3000)
AS gross_salary;

SELECT Calculate_Gross_Salary(40000, 8000, 3000) AS gross_salary;

DROP FUNCTION IF EXISTS Calculate_Net_Salary;

DELIMITER //

CREATE FUNCTION Calculate_Net_Salary(
    gross DECIMAL(12,2),
    deduction DECIMAL(12,2)
)
RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN
    RETURN gross - deduction;
END //

DELIMITER ;

DELIMITER //

CREATE FUNCTION Calculate_Net_Salary(
    gross DECIMAL(12,2),
    deduction DECIMAL(12,2)
)
RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN
    RETURN gross - deduction;
END //

DELIMITER ;

SELECT Calculate_Net_Salary(51000, 3500) AS net_salary;

DROP PROCEDURE IF EXISTS Get_Employee_Payroll;

DELIMITER //

CREATE PROCEDURE Get_Employee_Payroll(
    IN emp_id INT
)
BEGIN
    SELECT *
    FROM Payroll
    WHERE employee_id = emp_id;
END //

DELIMITER ;

CALL Get_Employee_Payroll(1);

DROP PROCEDURE IF EXISTS Get_Total_Employees;

DELIMITER //

CREATE PROCEDURE Get_Total_Employees(
    OUT total INT
)
BEGIN
    SELECT COUNT(*) INTO total
    FROM Employee;
END //

DELIMITER ;

CALL Get_Total_Employees(@total);

SELECT @total AS total_employees;

DROP PROCEDURE IF EXISTS Add_Bonus;

DELIMITER //

CREATE PROCEDURE Add_Bonus(
    INOUT salary DECIMAL(12,2),
    IN bonus DECIMAL(12,2)
)
BEGIN
    SET salary = salary + bonus;
END //

DELIMITER ;


DELIMITER //

CREATE PROCEDURE Add_Bonus(
    INOUT salary DECIMAL(12,2),
    IN bonus DECIMAL(12,2)
)
BEGIN
    SET salary = salary + bonus;
END //

DELIMITER ;

SET @salary = 40000;

CALL Add_Bonus(@salary, 5000);

SELECT @salary AS updated_salary;

DROP PROCEDURE IF EXISTS Error_Demo;

DELIMITER //

CREATE PROCEDURE Error_Demo()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'An SQL error occurred' AS message;
    END;

    SELECT * FROM Invalid_Table;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE Error_Demo()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'An SQL error occurred' AS message;
    END;

    SELECT * FROM Invalid_Table;
END //

DELIMITER ;

CALL Error_Demo();

DROP PROCEDURE IF EXISTS Employee_Cursor;

DELIMITER //

CREATE PROCEDURE Employee_Cursor()
BEGIN
    DECLARE finished INT DEFAULT 0;
    DECLARE emp_name VARCHAR(100);

    DECLARE emp_cursor CURSOR FOR
        SELECT first_name FROM Employee;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET finished = 1;

    OPEN emp_cursor;

    read_loop: LOOP

        FETCH emp_cursor INTO emp_name;

        IF finished = 1 THEN
            LEAVE read_loop;
        END IF;

        SELECT emp_name AS employee_name;

    END LOOP;

    CLOSE emp_cursor;
END //

DELIMITER ;

CALL Error_Demo();

DROP PROCEDURE IF EXISTS Employee_Cursor;

DELIMITER //

CREATE PROCEDURE Employee_Cursor()
BEGIN
    DECLARE finished INT DEFAULT 0;
    DECLARE emp_name VARCHAR(100);

    DECLARE emp_cursor CURSOR FOR
        SELECT first_name FROM Employee;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET finished = 1;

    OPEN emp_cursor;

    read_loop: LOOP
        FETCH emp_cursor INTO emp_name;

        IF finished = 1 THEN
            LEAVE read_loop;
        END IF;

        SELECT emp_name AS employee_name;
    END LOOP;

    CLOSE emp_cursor;
END //

DELIMITER ;

CALL Employee_Cursor();

DROP TRIGGER IF EXISTS Validate_Payroll;

DELIMITER //

CREATE TRIGGER Validate_Payroll
BEFORE INSERT ON Payroll
FOR EACH ROW
BEGIN
    IF NEW.gross_salary < 0
       OR NEW.total_deductions < 0
       OR NEW.net_salary < 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Salary values cannot be negative';

    END IF;

    IF NEW.total_deductions > NEW.gross_salary
       OR NEW.net_salary <>
       NEW.gross_salary - NEW.total_deductions THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Invalid payroll calculation';

    END IF;
END //

DELIMITER ;

DROP TRIGGER IF EXISTS Validate_Payroll_Update;

DELIMITER //

CREATE TRIGGER Validate_Payroll_Update
BEFORE UPDATE ON Payroll
FOR EACH ROW
BEGIN
    IF NEW.gross_salary < 0
       OR NEW.total_deductions < 0
       OR NEW.total_deductions > NEW.gross_salary
       OR NEW.net_salary <>
       NEW.gross_salary - NEW.total_deductions THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid payroll values';

    END IF;
END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER Validate_Payroll_Update
BEFORE UPDATE ON Payroll
FOR EACH ROW
BEGIN
    IF NEW.gross_salary < 0
       OR NEW.total_deductions < 0
       OR NEW.net_salary < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Salary values cannot be negative';
    END IF;

    IF NEW.total_deductions > NEW.gross_salary
       OR NEW.net_salary <>
       NEW.gross_salary - NEW.total_deductions THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid payroll calculation';
    END IF;
END //

DELIMITER ;

SHOW TRIGGERS
WHERE `Trigger` = 'Validate_Payroll_Update';

SHOW TRIGGERS
WHERE `Trigger` = 'Validate_Payroll_Update';


DROP PROCEDURE IF EXISTS Process_Monthly_Payroll;

DELIMITER //

CREATE PROCEDURE Process_Monthly_Payroll(
    IN p_month INT,
    IN p_year INT
)
BEGIN
    DECLARE finished INT DEFAULT 0;
    DECLARE v_employee_id INT;
    DECLARE v_basic DECIMAL(12,2);
    DECLARE v_hra DECIMAL(12,2);
    DECLARE v_travel DECIMAL(12,2);
    DECLARE v_other DECIMAL(12,2);
    DECLARE v_pf DECIMAL(12,2);
    DECLARE v_tax DECIMAL(12,2);
    DECLARE v_gross DECIMAL(12,2);
    DECLARE v_deductions DECIMAL(12,2);
    DECLARE v_net DECIMAL(12,2);

    DECLARE salary_cursor CURSOR FOR
        SELECT employee_id, basic_salary, hra,
               travel_allowance, other_allowance,
               pf_deduction, tax_deduction
        FROM Salary_Structure;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET finished = 1;

    IF p_month < 1 OR p_month > 12 OR p_year < 2000 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid payroll month or year';
    END IF;

    START TRANSACTION;

    OPEN salary_cursor;

    payroll_loop: LOOP
        FETCH salary_cursor INTO
            v_employee_id, v_basic, v_hra,
            v_travel, v_other, v_pf, v_tax;

        IF finished = 1 THEN
            LEAVE payroll_loop;
        END IF;

        SET v_gross = v_basic + v_hra + v_travel + v_other;
        SET v_deductions = v_pf + v_tax;
        SET v_net = v_gross - v_deductions;

        INSERT INTO Payroll (
            employee_id, payroll_month, payroll_year,
            gross_salary, total_deductions, net_salary,
            payroll_status
        )
        VALUES (
            v_employee_id, p_month, p_year,
            v_gross, v_deductions, v_net, 'processed'
        )
        ON DUPLICATE KEY UPDATE
            gross_salary = v_gross,
            total_deductions = v_deductions,
            net_salary = v_net,
            payroll_status = 'processed';
    END LOOP;

    CLOSE salary_cursor;

    COMMIT;
END //

DELIMITER ;

SHOW PROCEDURE STATUS
WHERE Db = 'peoplepay'
AND Name = 'Process_Monthly_Payroll';

CALL Process_Monthly_Payroll(12, 2026);

SELECT *
FROM Payroll
WHERE payroll_month = 12
AND payroll_year = 2026;

INSERT INTO Payslip (payroll_id, generated_date)
SELECT payroll_id, CURDATE()
FROM Payroll
WHERE payroll_month = 12
  AND payroll_year = 2026
  AND payroll_status = 'processed'
ON DUPLICATE KEY UPDATE
    generated_date = CURDATE();
    
    SELECT *
FROM Payslip;

INSERT INTO Payment (
    payroll_id,
    payment_date,
    payment_method,
    payment_status
)
SELECT
    payroll_id,
    NULL,
    'bank_transfer',
    'pending'
FROM Payroll
WHERE payroll_month = 12
  AND payroll_year = 2026
  AND payroll_status = 'processed'
ON DUPLICATE KEY UPDATE
    payment_status = 'pending';
    
    SELECT * FROM Payment;
    
    SELECT
    e.employee_id,
    e.first_name,
    e.last_name,
    p.payroll_month,
    p.payroll_year,
    p.gross_salary,
    p.total_deductions,
    p.net_salary,
    p.payroll_status
FROM Employee e
INNER JOIN Payroll p
    ON e.employee_id = p.employee_id
ORDER BY e.employee_id;

SELECT
    payroll_year,
    payroll_month,
    COUNT(*) AS total_employees,
    SUM(gross_salary) AS total_gross_salary,
    SUM(total_deductions) AS total_deductions,
    SUM(net_salary) AS total_net_salary
FROM Payroll
GROUP BY payroll_year, payroll_month
ORDER BY payroll_year, payroll_month;

SELECT
    e.employee_id,
    e.first_name,
    e.last_name,
    p.payroll_month,
    p.payroll_year,
    p.net_salary,
    pm.payment_date,
    pm.payment_method,
    pm.payment_status
FROM Payment pm
INNER JOIN Payroll p
    ON pm.payroll_id = p.payroll_id
INNER JOIN Employee e
    ON p.employee_id = e.employee_id
ORDER BY e.employee_id;

SELECT
    ps.payslip_id,
    e.employee_id,
    e.first_name,
    e.last_name,
    p.payroll_month,
    p.payroll_year,
    p.gross_salary,
    p.total_deductions,
    p.net_salary,
    ps.generated_date,
    ps.payslip_status
FROM Payslip ps
INNER JOIN Payroll p
    ON ps.payroll_id = p.payroll_id
INNER JOIN Employee e
    ON p.employee_id = e.employee_id
ORDER BY e.employee_id;


SELECT
    ps.payslip_id,
    e.employee_id,
    e.first_name,
    e.last_name,
    p.payroll_month,
    p.payroll_year,
    p.gross_salary,
    p.total_deductions,
    p.net_salary,
    ps.generated_date
FROM Payslip ps
INNER JOIN Payroll p
    ON ps.payroll_id = p.payroll_id
INNER JOIN Employee e
    ON p.employee_id = e.employee_id
ORDER BY e.employee_id;

SELECT * FROM Payroll;
SELECT * FROM Payslip;
SELECT * FROM Payment;
SHOW TRIGGERS;

SHOW PROCEDURE STATUS
WHERE Db = 'peoplepay';

SELECT Calculate_Gross_Salary(40000, 8000, 3000) AS gross_salary;
SELECT Calculate_Net_Salary(51000, 3500) AS net_salary;
SHOW FUNCTION STATUS
WHERE Db = 'peoplepay';

CALL Get_Employee_Payroll(1);
CALL Get_Total_Employees(@total);
SELECT @total AS total_employees;

SET @salary = 40000;
CALL Add_Bonus(@salary, 5000);
SELECT @salary AS updated_salary;

CALL Error_Demo();
CALL Employee_Cursor();

SHOW PROCEDURE STATUS
WHERE Db = 'peoplepay'
AND Name = 'Employee_Cursor';

SHOW PROCEDURE STATUS
WHERE Db = 'peoplepay'
AND Name = 'Process_Monthly_Payroll';


DESCRIBE Payroll;
DESCRIBE Payslip;
DESCRIBE Payment;

SELECT
    payroll_id,
    employee_id,
    gross_salary,
    total_deductions,
    net_salary,
    (gross_salary - total_deductions) AS calculated_net_salary,
    CASE
        WHEN net_salary = gross_salary - total_deductions
        THEN 'Correct'
        ELSE 'Incorrect'
    END AS validation_status
FROM Payroll;

SELECT
    employee_id,
    payroll_month,
    payroll_year,
    COUNT(*) AS record_count
FROM Payroll
GROUP BY employee_id, payroll_month, payroll_year
HAVING COUNT(*) > 1;

SELECT
    p.payroll_id,
    p.employee_id,
    p.payroll_month,
    p.payroll_year
FROM Payroll p
LEFT JOIN Payslip ps
    ON p.payroll_id = ps.payroll_id
WHERE p.payroll_status = 'processed'
AND ps.payslip_id IS NULL;

SELECT
    p.payroll_id,
    p.employee_id,
    p.payroll_month,
    p.payroll_year
FROM Payroll p
LEFT JOIN Payment pm
    ON p.payroll_id = pm.payroll_id
WHERE p.payroll_status = 'processed'
AND pm.payment_id IS NULL;

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'peoplepay'
AND TABLE_NAME IN ('Payroll', 'Payslip', 'Payment')
AND REFERENCED_TABLE_NAME IS NOT NULL;

SHOW INDEX FROM Payroll;
SELECT
    payroll_status,
    COUNT(*) AS total_records
FROM Payroll
WHERE payroll_month = 12
AND payroll_year = 2026
GROUP BY payroll_status;

SELECT
    payment_status,
    COUNT(*) AS total_payments
FROM Payment
GROUP BY payment_status;

SELECT
    generated_date,
    COUNT(*) AS total_payslips
FROM Payslip
GROUP BY generated_date
ORDER BY generated_date;

SELECT
    TABLE_NAME,
    TABLE_TYPE
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'peoplepay'
AND TABLE_NAME IN (
    'Payroll',
    'Payslip',
    'Payment'
);