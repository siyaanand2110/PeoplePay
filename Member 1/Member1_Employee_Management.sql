CREATE DATABASE IF NOT EXISTS peoplepay;
USE peoplepay;

-- 1. DEPARTMENT TABLE
CREATE TABLE IF NOT EXISTS Department (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255)
) ENGINE=InnoDB;

-- 2. DESIGNATION TABLE
CREATE TABLE IF NOT EXISTS Designation (
    designation_id INT AUTO_INCREMENT PRIMARY KEY,
    designation_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255)
) ENGINE=InnoDB;

-- 3. EMPLOYEE TABLE
CREATE TABLE IF NOT EXISTS Employee (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_code VARCHAR(30) NOT NULL UNIQUE,
    first_name VARCHAR(80) NOT NULL,
    last_name VARCHAR(80) NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE,
    phone VARCHAR(25),
    joining_date DATE NOT NULL,
    employment_status ENUM(
        'active','inactive','on_leave','terminated'
    ) DEFAULT 'active',

    department_id INT NOT NULL,
    designation_id INT NOT NULL,
    manager_id INT NULL,

    FOREIGN KEY (department_id)
        REFERENCES Department(department_id),

    FOREIGN KEY (designation_id)
        REFERENCES Designation(designation_id),

    FOREIGN KEY (manager_id)
        REFERENCES Employee(employee_id)
        ON DELETE SET NULL
) ENGINE=InnoDB;

-- 4. EMPLOYEE HISTORY TABLE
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

-- 5. INSERT DEPARTMENTS
INSERT INTO Department
(department_name, description)
VALUES
('IT','Information Technology Department'),
('HR','Human Resource Department'),
('Finance','Finance Department'),
('Marketing','Marketing Department'),
('Sales','Sales Department');

-- 6. INSERT DESIGNATIONS
INSERT INTO Designation
(designation_name, description)
VALUES
('Manager','Manages department activities'),
('Team Leader','Leads a team'),
('Software Developer','Develops applications'),
('HR Executive','Handles human resources'),
('Accountant','Manages financial records'),
('Sales Executive','Handles sales activities');

-- 7. INSERT EMPLOYEES
INSERT INTO Employee
(employee_code,first_name,last_name,email,phone,
 joining_date,employment_status,department_id,
 designation_id,manager_id)
VALUES
('EMP001','Aarav','Sharma','aarav@peoplepay.com',
 '9876543210','2024-01-10','active',1,1,NULL),

('EMP002','Priya','Verma','priya@peoplepay.com',
 '9876543211','2024-02-15','active',2,1,NULL),

('EMP003','Rahul','Kumar','rahul@peoplepay.com',
 '9876543212','2024-03-20','active',3,1,NULL),

('EMP004','Ananya','Singh','ananya@peoplepay.com',
 '9876543213','2024-04-05','active',1,2,1),

('EMP005','Karan','Mehta','karan@peoplepay.com',
 '9876543214','2024-05-12','on_leave',1,3,1),

('EMP006','Neha','Gupta','neha@peoplepay.com',
 '9876543215','2024-06-18','active',2,4,2),

('EMP007','Rohan','Patel','rohan@peoplepay.com',
 '9876543216','2024-07-22','inactive',3,5,3),

('EMP008','Isha','Malhotra','isha@peoplepay.com',
 '9876543217','2024-08-11','active',4,6,NULL),

('EMP009','Arjun','Reddy','arjun@peoplepay.com',
 '9876543218','2024-09-14','active',5,6,NULL),

('EMP010','Simran','Kaur','simran@peoplepay.com',
 '9876543219','2024-10-19','terminated',1,3,1),

('EMP011','Vikram','Joshi','vikram@peoplepay.com',
 '9876543220','2025-01-10','active',1,3,1);

-- 8. INITIAL EMPLOYEE HISTORY
INSERT INTO Employee_History
(employee_id,department_id,designation_id,start_date,end_date)
SELECT employee_id,department_id,designation_id,
       joining_date,NULL
FROM Employee;

-- ==========================================
-- BASIC DQL QUERIES
-- ==========================================

-- Display all employees
SELECT * FROM Employee;

-- Display selected columns
SELECT first_name,last_name,email
FROM Employee;

-- Search employee by ID
SELECT * FROM Employee
WHERE employee_id=1;

-- Active employees
SELECT * FROM Employee
WHERE employment_status='active';

-- Search employee by name
SELECT * FROM Employee
WHERE first_name LIKE '%Rahul%'
   OR last_name LIKE '%Rahul%';

-- Sort employees
SELECT * FROM Employee
ORDER BY first_name ASC,last_name ASC;

-- Employees who joined in first half of 2024
SELECT * FROM Employee
WHERE joining_date BETWEEN '2024-01-01'
AND '2024-06-30';

-- ==========================================
-- RELATIONAL ALGEBRA: SELECTION & PROJECTION
-- ==========================================

-- Selection
SELECT * FROM Employee
WHERE department_id=1;

-- Projection
SELECT first_name,last_name
FROM Employee;

-- UNION SET OPERATION
SELECT first_name AS employee_name
FROM Employee
WHERE department_id=1

UNION

SELECT first_name
FROM Employee
WHERE department_id=2;

-- INTERSECTION: Employees who belong to IT and are active
SELECT employee_id, first_name
FROM Employee
WHERE department_id = 1
AND employment_status = 'active';

-- ==========================================
-- JOINS
-- ==========================================

-- Employee and Department
SELECT e.employee_id,e.first_name,e.last_name,
       d.department_name
FROM Employee e
INNER JOIN Department d
ON e.department_id=d.department_id;

-- Employee and Designation
SELECT e.first_name,ds.designation_name
FROM Employee e
INNER JOIN Designation ds
ON e.designation_id=ds.designation_id;

-- IT Department employees
SELECT e.*
FROM Employee e
INNER JOIN Department d
ON e.department_id=d.department_id
WHERE d.department_name='IT';

-- Employee and Manager (SELF JOIN)
SELECT e.first_name AS employee,
       m.first_name AS manager
FROM Employee e
LEFT JOIN Employee m
ON e.manager_id=m.employee_id;

-- ==========================================
-- AGGREGATE FUNCTIONS
-- ==========================================

SELECT COUNT(*) AS total_employees
FROM Employee;

SELECT COUNT(*) AS active_employees
FROM Employee
WHERE employment_status='active';

SELECT MIN(joining_date) AS earliest_joining,
       MAX(joining_date) AS latest_joining
FROM Employee;

SELECT department_id,COUNT(*) AS total_employees
FROM Employee
GROUP BY department_id;

SELECT department_id,COUNT(*) AS total_employees
FROM Employee
GROUP BY department_id
HAVING COUNT(*)>2;

-- ==========================================
-- EMPLOYEE HISTORY / TRANSFER
-- ==========================================

START TRANSACTION;

UPDATE Employee_History
SET end_date = CURDATE()
WHERE employee_id = 4
AND end_date IS NULL
AND (department_id <> 2 OR designation_id <> 4);

UPDATE Employee
SET department_id = 2,
    designation_id = 4
WHERE employee_id = 4
AND (department_id <> 2 OR designation_id <> 4);

INSERT INTO Employee_History
(employee_id, department_id, designation_id, start_date, end_date)
SELECT 4, 2, 4, CURDATE(), NULL
WHERE NOT EXISTS (
    SELECT 1
    FROM Employee_History
    WHERE employee_id = 4
    AND department_id = 2
    AND designation_id = 4
    AND end_date IS NULL
);

COMMIT;

-- Display employee history
SELECT e.first_name,e.last_name,
       d.department_name,ds.designation_name,
       eh.start_date,eh.end_date
FROM Employee_History eh
JOIN Employee e ON eh.employee_id=e.employee_id
JOIN Department d ON eh.department_id=d.department_id
JOIN Designation ds ON eh.designation_id=ds.designation_id
WHERE e.employee_id=4
ORDER BY eh.start_date;

-- ==========================================
-- FINAL VERIFICATION
-- ==========================================

SELECT * FROM Department;
SELECT * FROM Designation;
SELECT * FROM Employee;
SELECT * FROM Employee_History;
