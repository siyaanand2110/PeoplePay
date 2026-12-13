-- ==========================================
-- PEOPLEPAY - MEMBER 2
-- ATTENDANCE & LEAVE MANAGEMENT
-- ==========================================

USE peoplepay;

-- 1. ATTENDANCE TABLE
CREATE TABLE IF NOT EXISTS Attendance (
    attendance_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT NOT NULL,
    attendance_date DATE NOT NULL,
    attendance_status ENUM(
        'present','absent','leave'
    ) NOT NULL,
    overtime_hours DECIMAL(5,2) DEFAULT 0,

    FOREIGN KEY (employee_id)
        REFERENCES Employee(employee_id),

    UNIQUE(employee_id,attendance_date)
);

-- 2. LEAVE TYPE TABLE
CREATE TABLE IF NOT EXISTS Leave_Type (
    leave_type_id INT AUTO_INCREMENT PRIMARY KEY,
    leave_type_name VARCHAR(50) NOT NULL UNIQUE,
    annual_limit INT NOT NULL
);

-- 3. LEAVE APPLICATION TABLE
CREATE TABLE IF NOT EXISTS Leave_Application (
    leave_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT NOT NULL,
    leave_type_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    reason VARCHAR(255),
    approval_status ENUM(
        'pending','approved','rejected'
    ) DEFAULT 'pending',

    FOREIGN KEY (employee_id)
        REFERENCES Employee(employee_id),

    FOREIGN KEY (leave_type_id)
        REFERENCES Leave_Type(leave_type_id),

    CHECK (end_date >= start_date)
);

-- ==========================================
-- INSERT SAMPLE LEAVE TYPES
-- ==========================================

INSERT INTO Leave_Type
(leave_type_name,annual_limit)
VALUES
('Casual Leave',12),
('Sick Leave',10),
('Earned Leave',15);

-- ==========================================
-- INSERT ATTENDANCE RECORDS
-- ==========================================

INSERT INTO Attendance
(employee_id,attendance_date,attendance_status,overtime_hours)
VALUES
(1,'2026-12-01','present',2),
(2,'2026-12-01','present',0),
(3,'2026-12-01','absent',0),
(4,'2026-12-01','present',1),
(5,'2026-12-01','leave',0),
(6,'2026-12-01','present',0),
(7,'2026-12-01','present',0),
(8,'2026-12-01','present',1),
(9,'2026-12-01','present',0),
(10,'2026-12-01','absent',0),
(11,'2026-12-01','present',2);

-- ==========================================
-- INSERT LEAVE APPLICATIONS
-- ==========================================

INSERT INTO Leave_Application
(employee_id,leave_type_id,start_date,end_date,
 reason,approval_status)
VALUES
(1,1,'2026-12-05','2026-12-06',
 'Personal work','approved'),

(2,2,'2026-12-08','2026-12-09',
 'Medical leave','pending'),

(5,2,'2026-12-10','2026-12-12',
 'Health reasons','approved');

-- ==========================================
-- DDL OPERATIONS
-- ==========================================

-- ALTER TABLE
ALTER TABLE Attendance
ADD COLUMN remarks VARCHAR(255);

-- DROP example: use only on a temporary table
CREATE TABLE Temp_Test (
    id INT PRIMARY KEY
);

DROP TABLE Temp_Test;

-- ==========================================
-- DML OPERATIONS
-- ==========================================

-- INSERT
INSERT INTO Attendance
(employee_id,attendance_date,attendance_status,overtime_hours)
VALUES
(1,'2026-12-02','present',1);

-- UPDATE
UPDATE Attendance
SET overtime_hours=3
WHERE employee_id=1
AND attendance_date='2026-12-01';

-- DELETE
-- Demonstration using a temporary test record
DELETE FROM Attendance
WHERE employee_id=1
AND attendance_date='2026-12-02';

-- ==========================================
-- DQL OPERATIONS
-- ==========================================

SELECT * FROM Attendance;

SELECT * FROM Leave_Application;

-- Employees present
SELECT * FROM Attendance
WHERE attendance_status='present';

-- Sort attendance records
SELECT * FROM Attendance
ORDER BY attendance_date DESC;

-- BETWEEN
SELECT * FROM Attendance
WHERE attendance_date BETWEEN
'2026-12-01' AND '2026-12-31';

-- ==========================================
-- AGGREGATE FUNCTIONS
-- ==========================================

SELECT COUNT(*) AS total_records
FROM Attendance;

SELECT COUNT(*) AS present_days
FROM Attendance
WHERE attendance_status='present';

SELECT COUNT(*) AS absent_days
FROM Attendance
WHERE attendance_status='absent';

SELECT AVG(overtime_hours) AS average_overtime
FROM Attendance;

SELECT MAX(overtime_hours) AS maximum_overtime
FROM Attendance;

-- Attendance grouped by status
SELECT attendance_status,
       COUNT(*) AS total_days
FROM Attendance
GROUP BY attendance_status;

-- Employee-wise overtime
SELECT employee_id,
       SUM(overtime_hours) AS total_overtime
FROM Attendance
GROUP BY employee_id
HAVING SUM(overtime_hours)>0;

-- ==========================================
-- JOINS
-- ==========================================

-- INNER JOIN
SELECT e.first_name,e.last_name,
       a.attendance_date,a.attendance_status
FROM Employee e
INNER JOIN Attendance a
ON e.employee_id=a.employee_id;

-- LEFT JOIN
SELECT e.employee_id,e.first_name,
       a.attendance_date,a.attendance_status
FROM Employee e
LEFT JOIN Attendance a
ON e.employee_id=a.employee_id;

-- RIGHT JOIN
SELECT e.first_name,a.attendance_date,
       a.attendance_status
FROM Employee e
RIGHT JOIN Attendance a
ON e.employee_id=a.employee_id;

-- FULL OUTER JOIN EQUIVALENT IN MYSQL
SELECT e.employee_id,e.first_name,
       a.attendance_date,a.attendance_status
FROM Employee e
LEFT JOIN Attendance a
ON e.employee_id=a.employee_id

UNION

SELECT e.employee_id,e.first_name,
       a.attendance_date,a.attendance_status
FROM Employee e
RIGHT JOIN Attendance a
ON e.employee_id=a.employee_id;

-- ==========================================
-- SUBQUERIES
-- ==========================================

-- Employees who have attendance records
SELECT * FROM Employee
WHERE employee_id IN (
    SELECT employee_id FROM Attendance
);

-- Employees with overtime greater than average
SELECT * FROM Employee
WHERE employee_id IN (
    SELECT employee_id
    FROM Attendance
    WHERE overtime_hours > (
        SELECT AVG(overtime_hours)
        FROM Attendance
    )
);

-- Employees having pending leave
SELECT * FROM Employee
WHERE employee_id IN (
    SELECT employee_id
    FROM Leave_Application
    WHERE approval_status='pending'
);

-- ==========================================
-- SET OPERATIONS
-- ==========================================

-- UNION
SELECT employee_id FROM Attendance
WHERE attendance_status='present'

UNION

SELECT employee_id FROM Attendance
WHERE attendance_status='absent';

-- INTERSECT
-- Supported in MySQL 8.0.31 and later
SELECT employee_id FROM Attendance
WHERE attendance_status='present'

INTERSECT

SELECT employee_id FROM Leave_Application
WHERE approval_status='approved';

-- EXCEPT (MySQL 8.0.31 and later)
SELECT employee_id FROM Employee

EXCEPT

SELECT employee_id FROM Attendance;

-- ==========================================
-- DCL: GRANT AND REVOKE
-- Run as an authorized database administrator.
-- ==========================================

CREATE USER IF NOT EXISTS
'peoplepay_user'@'localhost'
IDENTIFIED BY 'ChangeThisPassword123!';

GRANT SELECT,INSERT,UPDATE
ON peoplepay.*
TO 'peoplepay_user'@'localhost';

SHOW GRANTS FOR 'peoplepay_user'@'localhost';

REVOKE UPDATE
ON peoplepay.*
FROM 'peoplepay_user'@'localhost';

-- ==========================================
-- FINAL REPORTS
-- ==========================================

-- Employee attendance report
SELECT e.employee_id,e.first_name,
       COUNT(a.attendance_id) AS total_records,
       SUM(a.attendance_status='present') AS present_days,
       SUM(a.attendance_status='absent') AS absent_days,
       SUM(a.overtime_hours) AS total_overtime
FROM Employee e
LEFT JOIN Attendance a
ON e.employee_id=a.employee_id
GROUP BY e.employee_id,e.first_name;

-- Pending leave report
SELECT e.first_name,e.last_name,
       lt.leave_type_name,
       l.start_date,l.end_date
FROM Leave_Application l
JOIN Employee e ON l.employee_id=e.employee_id
JOIN Leave_Type lt ON l.leave_type_id=lt.leave_type_id
WHERE l.approval_status='pending';

-- Display all tables
SELECT * FROM Attendance;
SELECT * FROM Leave_Type;
SELECT * FROM Leave_Application;