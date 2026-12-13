-- ==========================================
-- PEOPLEPAY - MEMBER 3
-- SALARY STRUCTURE & DATABASE OPTIMIZATION
-- ==========================================


CREATE DATABASE IF NOT EXISTS peoplepay;
USE peoplepay;

-- ==========================================
-- 1. SALARY STRUCTURE TABLE
-- ==========================================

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

-- ==========================================
-- 2. SALARY COMPONENT TABLE
-- ==========================================

CREATE TABLE IF NOT EXISTS Salary_Component (
    component_id INT AUTO_INCREMENT PRIMARY KEY,
    component_name VARCHAR(100) NOT NULL UNIQUE,
    component_type ENUM(
        'earning','deduction'
    ) NOT NULL
);

-- ==========================================
-- 3. INSERT SALARY COMPONENTS
-- ==========================================

INSERT INTO Salary_Component
(component_name,component_type)
VALUES
('Basic Salary','earning'),
('HRA','earning'),
('Travel Allowance','earning'),
('Other Allowance','earning'),
('Provident Fund','deduction'),
('Tax Deduction','deduction');

-- ==========================================
-- 4. INSERT SAMPLE SALARY RECORDS
-- ==========================================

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

-- ==========================================
-- 5. SALARY CALCULATIONS
-- ==========================================

-- Gross salary
SELECT employee_id,
       basic_salary+hra+
       travel_allowance+other_allowance
       AS gross_salary
FROM Salary_Structure;

-- Total deductions
SELECT employee_id,
       pf_deduction+tax_deduction
       AS total_deductions
FROM Salary_Structure;

-- Net salary
SELECT employee_id,
       (basic_salary+hra+
       travel_allowance+other_allowance)
       -(pf_deduction+tax_deduction)
       AS net_salary
FROM Salary_Structure;

-- Complete salary report
SELECT e.employee_id,e.first_name,
       s.basic_salary,
       (s.basic_salary+s.hra+
       s.travel_allowance+s.other_allowance)
       AS gross_salary,
       (s.pf_deduction+s.tax_deduction)
       AS total_deductions,
       (s.basic_salary+s.hra+
       s.travel_allowance+s.other_allowance-
       s.pf_deduction-s.tax_deduction)
       AS net_salary
FROM Employee e
JOIN Salary_Structure s
ON e.employee_id=s.employee_id;

-- ==========================================
-- 6. VIEWS
-- ==========================================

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
ON e.department_id=d.department_id
JOIN Salary_Structure s
ON e.employee_id=s.employee_id;

-- Display view
SELECT * FROM Employee_Salary_View;

-- Update through a simple updatable view
CREATE OR REPLACE VIEW Salary_Basic_View AS
SELECT employee_id,basic_salary
FROM Salary_Structure;

UPDATE Salary_Basic_View
SET basic_salary=41000
WHERE employee_id=1;

-- Drop view demonstration
CREATE OR REPLACE VIEW Temp_Salary_View AS
SELECT employee_id,basic_salary
FROM Salary_Structure;

DROP VIEW Temp_Salary_View;
-- ==========================================
-- 7. FUNCTIONAL DEPENDENCIES
-- ==========================================

-- Employee ID determines employee details.
-- employee_id -> first_name, last_name, email
-- department_id -> department_name
-- designation_id -> designation_name
-- employee_id -> salary details

-- ==========================================
-- 8. NORMALIZATION DEMONSTRATION
-- ==========================================

-- 1NF: Atomic values.
-- 2NF: Remove partial dependencies.
-- 3NF: Remove transitive dependencies.
-- BCNF: Every determinant must be a candidate key.

-- Example normalized structure:
-- Employee(employee_id, employee_code, first_name,
--          department_id, designation_id)
--
-- Department(department_id, department_name)
--
-- Designation(designation_id, designation_name)
--
-- Salary_Structure(employee_id, basic_salary,
--                  hra, allowances, deductions)

-- ==========================================
-- 9. INDEXING
-- ==========================================

-- Secondary index
CREATE INDEX idx_salary_basic
ON Salary_Structure(basic_salary);

-- Composite index
CREATE INDEX idx_salary_employee
ON Salary_Structure(employee_id,basic_salary);

DROP INDEX idx_component_name ON Salary_Component;

-- Unique index
CREATE UNIQUE INDEX idx_component_name
ON Salary_Component(component_name);

-- Display indexes
SHOW INDEX FROM Salary_Structure;

SHOW INDEX FROM Employee;

-- Check query execution
EXPLAIN
SELECT * FROM Salary_Structure
WHERE employee_id=1;

-- Drop index demonstration
CREATE INDEX idx_temp_salary
ON Salary_Structure(tax_deduction);

DROP INDEX idx_temp_salary
ON Salary_Structure;

-- ==========================================
-- 10. HASHING DEMONSTRATION
-- ==========================================

-- MEMORY tables support HASH indexes.
-- This is only a temporary demonstration.

CREATE TABLE Hash_Demo (
    id INT NOT NULL,
    employee_name VARCHAR(100),
    INDEX (id) USING HASH
) ENGINE = MEMORY;
INSERT INTO Hash_Demo
VALUES (1,'Aarav'),(2,'Priya'),(3,'Rahul');

SELECT * FROM Hash_Demo
WHERE id=1;

DROP TABLE Hash_Demo;

-- ==========================================
-- 11. B-TREE / CLUSTERED INDEX
-- ==========================================

-- InnoDB uses a clustered index for the PRIMARY KEY.
-- Secondary indexes are generally B-tree indexes.
-- MySQL does not provide a direct CLUSTERED INDEX
-- CREATE command for InnoDB.

SHOW INDEX FROM Employee;

-- ==========================================
-- FINAL VERIFICATION
-- ==========================================

SELECT * FROM Salary_Structure;
SELECT * FROM Salary_Component;
SELECT * FROM Employee_Salary_View;