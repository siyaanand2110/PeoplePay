CREATE SCHEMA peoplepay;
CREATE DATABASE IF NOT EXISTS peoplepay;

USE peoplepay;

-- 1. Department table
CREATE TABLE IF NOT EXISTS Department (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255)
) ENGINE=InnoDB;


-- 2. Designation table
CREATE TABLE IF NOT EXISTS Designation (
    designation_id INT AUTO_INCREMENT PRIMARY KEY,
    designation_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255)
) ENGINE=InnoDB;


-- 3. Employee table
CREATE TABLE IF NOT EXISTS Employee (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_code VARCHAR(30) NOT NULL UNIQUE,
    first_name VARCHAR(80) NOT NULL,
    last_name VARCHAR(80) NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE,
    phone VARCHAR(25),
    joining_date DATE NOT NULL,
    employment_status ENUM(
        'active',
        'inactive',
        'on_leave',
        'terminated'
    ) NOT NULL DEFAULT 'active',

    department_id INT NOT NULL,
    designation_id INT NOT NULL,
    manager_id INT NULL,

    CONSTRAINT fk_employee_department
        FOREIGN KEY (department_id)
        REFERENCES Department(department_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_employee_designation
        FOREIGN KEY (designation_id)
        REFERENCES Designation(designation_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_employee_manager
        FOREIGN KEY (manager_id)
        REFERENCES Employee(employee_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE=InnoDB;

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


IINSERT INTO Department (department_name, description)
VALUES
('IT', 'Information Technology Department'),
('HR', 'Human Resource Department'),
('Finance', 'Finance and Accounts Department'),
('Marketing', 'Marketing Department'),
('Sales', 'Sales Department');

INSERT INTO Designation (designation_name, description)
VALUES
('Manager', 'Manages department activities'),
('Team Leader', 'Leads a team of employees'),
('Software Developer', 'Develops software applications'),
('HR Executive', 'Handles human resources'),
('Accountant', 'Manages financial records'),
('Sales Executive', 'Handles sales activities');

INSERT INTO Employee
(employee_code, first_name, last_name, email, phone,
 joining_date, employment_status, department_id,
 designation_id, manager_id)
VALUES
('EMP001', 'Aarav', 'Sharma', 'aarav@peoplepay.com',
 '9876543210', '2024-01-10', 'active', 1, 1, NULL),

('EMP002', 'Priya', 'Verma', 'priya@peoplepay.com',
 '9876543211', '2024-02-15', 'active', 2, 1, NULL),

('EMP003', 'Rahul', 'Kumar', 'rahul@peoplepay.com',
 '9876543212', '2024-03-20', 'active', 3, 1, NULL),

('EMP004', 'Ananya', 'Singh', 'ananya@peoplepay.com',
 '9876543213', '2024-04-05', 'active', 1, 2, NULL),

('EMP005', 'Karan', 'Mehta', 'karan@peoplepay.com',
 '9876543214', '2024-05-12', 'on_leave', 1, 3, NULL),

('EMP006', 'Neha', 'Gupta', 'neha@peoplepay.com',
 '9876543215', '2024-06-18', 'active', 2, 4, NULL),

('EMP007', 'Rohan', 'Patel', 'rohan@peoplepay.com',
 '9876543216', '2024-07-22', 'inactive', 3, 5, NULL),

('EMP008', 'Isha', 'Malhotra', 'isha@peoplepay.com',
 '9876543217', '2024-08-11', 'active', 4, 6, NULL),

('EMP009', 'Arjun', 'Reddy', 'arjun@peoplepay.com',
 '9876543218', '2024-09-14', 'active', 5, 6, NULL),

('EMP010', 'Simran', 'Kaur', 'simran@peoplepay.com',
 '9876543219', '2024-10-19', 'terminated', 1, 3, NULL);
 
 INSERT INTO Employee
(employee_code, first_name, last_name, email, phone,
 joining_date, employment_status, department_id,
 designation_id, manager_id)
VALUES
('EMP011', 'Vikram', 'Joshi', 'vikram@peoplepay.com',
 '9876543220', '2025-01-10', 'active', 1, 3, NULL);
 
 
 INSERT INTO Employee_History
(employee_id, department_id, designation_id, start_date, end_date)
SELECT
    e.employee_id,
    e.department_id,
    e.designation_id,
    e.joining_date,
    NULL
FROM Employee e
WHERE NOT EXISTS (
    SELECT 1
    FROM Employee_History eh
    WHERE eh.employee_id = e.employee_id
);


UPDATE Employee
SET employment_status = 'terminated'
WHERE employee_id = 11;
 
 UPDATE Employee
SET manager_id = 1
WHERE employee_id IN (4, 5);

UPDATE Employee
SET manager_id = 2
WHERE employee_id = 6;



SELECT * FROM Employee;

SELECT first_name, last_name, email
FROM Employee;

SELECT *
FROM Employee
WHERE employee_id = 1;

SELECT *
FROM Employee
WHERE employment_status = 'active';

SELECT *
FROM Employee
WHERE first_name LIKE '%Rahul%'
   OR last_name LIKE '%Rahul%';
   
SELECT *
FROM Employee
ORDER BY first_name ASC, last_name ASC;

SELECT *
FROM Employee
WHERE joining_date BETWEEN '2024-01-01' AND '2024-06-30';

SELECT e.employee_id, e.first_name,
       e.last_name, d.department_name
FROM Employee e
INNER JOIN Department d
ON e.department_id = d.department_id;

SELECT e.employee_id, e.first_name,
       e.last_name, ds.designation_name
FROM Employee e
INNER JOIN Designation ds
ON e.designation_id = ds.designation_id;

SELECT e.employee_id, e.first_name,
       e.last_name, d.department_name
FROM Employee e
INNER JOIN Department d
ON e.department_id = d.department_id
WHERE d.department_name = 'IT';

SELECT COUNT(*) AS total_employees
FROM Employee;

SELECT d.department_name,
       COUNT(e.employee_id) AS total_employees
FROM Department d
LEFT JOIN Employee e
ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name;

SELECT d.department_name,
       COUNT(e.employee_id) AS total_employees
FROM Department d
INNER JOIN Employee e
ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
HAVING COUNT(e.employee_id) > 2;

INSERT INTO Employee
(employee_code, first_name, last_name, email,
 phone, joining_date, employment_status,
 department_id, designation_id, manager_id)
VALUES
('EMP011', 'Vikram', 'Joshi', 'vikram@peoplepay.com',
 '9876543220', '2025-01-10', 'active', 1, 3, 1);
 
 UPDATE Employee
SET phone = '9998887776'
WHERE employee_id = 1;

START TRANSACTION;

INSERT INTO Employee_History
(employee_id, department_id, designation_id,
 start_date, end_date)
SELECT
    employee_id,
    department_id,
    designation_id,
    joining_date,
    CURDATE()
FROM Employee
WHERE employee_id = 4;

UPDATE Employee
SET department_id = 2,
    designation_id = 4
WHERE employee_id = 4;

COMMIT;

SELECT
    e.employee_id,
    e.first_name,
    e.last_name,
    d.department_name,
    ds.designation_name,
    eh.start_date,
    eh.end_date
FROM Employee_History eh
INNER JOIN Employee e
    ON eh.employee_id = e.employee_id
INNER JOIN Department d
    ON eh.department_id = d.department_id
INNER JOIN Designation ds
    ON eh.designation_id = ds.designation_id
WHERE e.employee_id = 4
ORDER BY eh.start_date;
SELECT ds.designation_name,
       COUNT(e.employee_id) AS total_employees
FROM Designation ds
LEFT JOIN Employee e
ON ds.designation_id = e.designation_id
GROUP BY ds.designation_id, ds.designation_name;

SELECT *
FROM Employee
WHERE manager_id IS NULL;

SELECT COUNT(*) FROM Department;

SELECT COUNT(*) FROM Designation;

SELECT COUNT(*) FROM Employee;

SELECT COUNT(*) FROM Employee_History;

SELECT employee_id, employee_code, first_name
FROM Employee;