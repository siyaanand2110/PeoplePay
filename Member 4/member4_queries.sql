-- =========================================
-- MEMBER 4
-- PAYSLIPS, PAYMENTS & PAYROLL REPORTS
-- =========================================

USE peoplepay;


-- =========================================
-- SECTION 1: PAYSLIP MANAGEMENT
-- =========================================


-- =========================================
-- SECTION 2: PAYMENT MANAGEMENT
-- =========================================


-- =========================================
-- SECTION 3: PAYROLL REPORTS
-- =========================================


-- =========================================
-- SECTION 1: PAYSLIP MANAGEMENT
-- =========================================

CREATE TABLE IF NOT EXISTS Payslip (
    payslip_id INT AUTO_INCREMENT PRIMARY KEY,

    employee_id INT NOT NULL,

    salary_month DATE NOT NULL,

    basic_salary DECIMAL(12,2) NOT NULL,
    allowances DECIMAL(12,2) DEFAULT 0.00,
    gross_salary DECIMAL(12,2) NOT NULL,

    total_deductions DECIMAL(12,2) DEFAULT 0.00,
    net_salary DECIMAL(12,2) NOT NULL,

    generated_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    payslip_status ENUM('generated', 'cancelled')
        DEFAULT 'generated',

    CONSTRAINT fk_payslip_employee
        FOREIGN KEY (employee_id)
        REFERENCES Employee(employee_id),

    CONSTRAINT unique_employee_month
        UNIQUE (employee_id, salary_month),

    CONSTRAINT chk_payslip_amounts
        CHECK (
            basic_salary >= 0
            AND allowances >= 0
            AND gross_salary >= 0
            AND total_deductions >= 0
            AND net_salary >= 0
        )
) ENGINE=InnoDB;

USE peoplepay;

CREATE TABLE IF NOT EXISTS Payment (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    payslip_id INT NOT NULL,
    payment_date DATE NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    payment_method ENUM(
        'bank_transfer',
        'cash',
        'cheque',
        'other'
    ) NOT NULL,
    payment_status ENUM(
        'pending',
        'paid',
        'failed'
    ) DEFAULT 'pending',
    transaction_reference VARCHAR(100) UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_payment_payslip
        FOREIGN KEY (payslip_id)
        REFERENCES Payslip(payslip_id),

    CONSTRAINT chk_payment_amount
        CHECK (amount > 0)
) ENGINE=InnoDB;

SELECT
    e.employee_id,
    e.employee_code,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    p.salary_month,
    p.gross_salary,
    p.total_deductions,
    p.net_salary,
    p.payslip_status
FROM Employee e
JOIN Payslip p
    ON e.employee_id = p.employee_id
ORDER BY p.salary_month DESC;

SELECT
    e.employee_code,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    p.salary_month,
    pay.payment_date,
    pay.amount,
    pay.payment_method,
    pay.payment_status
FROM Payment pay
JOIN Payslip p
    ON pay.payslip_id = p.payslip_id
JOIN Employee e
    ON p.employee_id = e.employee_id
ORDER BY pay.payment_date DESC;

SELECT
    p.salary_month,
    COUNT(DISTINCT p.payslip_id) AS total_payslips,
    SUM(p.net_salary) AS total_net_salary,
    COALESCE(SUM(
        CASE
            WHEN pay.payment_status = 'paid'
            THEN pay.amount
            ELSE 0
        END
    ), 0) AS total_paid
FROM Payslip p
LEFT JOIN Payment pay
    ON p.payslip_id = pay.payslip_id
GROUP BY p.salary_month
ORDER BY p.salary_month DESC;

-- 4. Pending Payments Report

SELECT
    e.employee_code,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    p.salary_month,
    p.net_salary,
    COALESCE(SUM(
        CASE
            WHEN pay.payment_status = 'paid'
            THEN pay.amount
            ELSE 0
        END
    ), 0) AS amount_paid,

    p.net_salary - COALESCE(SUM(
        CASE
            WHEN pay.payment_status = 'paid'
            THEN pay.amount
            ELSE 0
        END
    ), 0) AS pending_amount

FROM Payslip p
JOIN Employee e
    ON p.employee_id = e.employee_id
LEFT JOIN Payment pay
    ON p.payslip_id = pay.payslip_id

WHERE p.payslip_status = 'generated'

GROUP BY
    p.payslip_id,
    e.employee_code,
    e.first_name,
    e.last_name,
    p.salary_month,
    p.net_salary

HAVING pending_amount > 0

ORDER BY p.salary_month DESC;

-- 5. Department-wise Payroll Report

SELECT
    d.department_name,
    COUNT(DISTINCT e.employee_id) AS total_employees,
    COUNT(p.payslip_id) AS total_payslips,
    COALESCE(SUM(p.gross_salary), 0) AS total_gross_salary,
    COALESCE(SUM(p.total_deductions), 0) AS total_deductions,
    COALESCE(SUM(p.net_salary), 0) AS total_net_salary

FROM Department d

LEFT JOIN Employee e
    ON d.department_id = e.department_id

LEFT JOIN Payslip p
    ON e.employee_id = p.employee_id
    AND p.payslip_status = 'generated'

GROUP BY
    d.department_id,
    d.department_name

ORDER BY total_net_salary DESC;

-- 6. Search Payslip by Employee Code and Salary Month

SELECT
    e.employee_code,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    p.salary_month,
    p.basic_salary,
    p.allowances,
    p.gross_salary,
    p.total_deductions,
    p.net_salary,
    p.generated_date,
    p.payslip_status

FROM Payslip p

JOIN Employee e
    ON p.employee_id = e.employee_id

WHERE e.employee_code = 'EMP001'
AND p.salary_month = '2026-12-01';

-- 7. Payment Status Summary

SELECT
    payment_status,
    COUNT(*) AS total_transactions,
    COALESCE(SUM(amount), 0) AS total_amount

FROM Payment

GROUP BY payment_status

ORDER BY payment_status;

-- 8. Employee-wise Payment Summary

SELECT
    e.employee_code,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    COUNT(DISTINCT p.payslip_id) AS total_payslips,
    COALESCE(SUM(p.net_salary), 0) AS total_salary,

    COALESCE(SUM(
        COALESCE(pay.paid_amount, 0)
    ), 0) AS total_paid,

    COALESCE(SUM(
        p.net_salary - COALESCE(pay.paid_amount, 0)
    ), 0) AS pending_amount

FROM Employee e

LEFT JOIN Payslip p
    ON e.employee_id = p.employee_id
    AND p.payslip_status = 'generated'

LEFT JOIN (
    SELECT
        payslip_id,
        SUM(amount) AS paid_amount
    FROM Payment
    WHERE payment_status = 'paid'
    GROUP BY payslip_id
) pay
    ON p.payslip_id = pay.payslip_id

GROUP BY
    e.employee_id,
    e.employee_code,
    e.first_name,
    e.last_name

ORDER BY e.employee_id;

-- 1. Employee Payslip Report

SELECT
    ps.payslip_id,
    ps.payslip_number,
    e.employee_code,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    pr.payroll_month,
    pd.gross_pay,
    pd.total_deduction,
    pd.net_pay,
    ps.issued_at,
    ps.document_path

FROM payslip ps

JOIN payroll_detail pd
    ON ps.payroll_detail_id = pd.payroll_detail_id

JOIN employee e
    ON pd.employee_id = e.employee_id

JOIN payroll pr
    ON pd.payroll_id = pr.payroll_id

ORDER BY pr.payroll_month DESC;

-- 2. Employee Payment History Report

SELECT
    pay.payment_id,
    e.employee_code,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    pr.payroll_month,
    pay.payment_date,
    pay.amount,
    pay.payment_method,
    pay.reference_number,
    pay.payment_status

FROM payment pay

JOIN payroll_detail pd
    ON pay.payroll_detail_id = pd.payroll_detail_id

JOIN employee e
    ON pd.employee_id = e.employee_id

JOIN payroll pr
    ON pd.payroll_id = pr.payroll_id

ORDER BY pay.payment_date DESC;

-- 3. Monthly Payment Summary Report

SELECT
    pr.payroll_month,

    COUNT(pay.payment_id) AS total_transactions,

    COALESCE(SUM(
        CASE
            WHEN pay.payment_status = 'paid'
            THEN pay.amount
            ELSE 0
        END
    ), 0) AS total_paid,

    COALESCE(SUM(
        CASE
            WHEN pay.payment_status = 'pending'
            THEN pay.amount
            ELSE 0
        END
    ), 0) AS total_pending,

    COALESCE(SUM(
        CASE
            WHEN pay.payment_status = 'failed'
            THEN pay.amount
            ELSE 0
        END
    ), 0) AS total_failed

FROM payroll pr

JOIN payroll_detail pd
    ON pr.payroll_id = pd.payroll_id

LEFT JOIN payment pay
    ON pd.payroll_detail_id = pay.payroll_detail_id

GROUP BY pr.payroll_month

ORDER BY pr.payroll_month DESC;

-- 4. Pending Payment Report

SELECT
    e.employee_code,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    pr.payroll_month,
    pd.net_pay,

    COALESCE(pay.total_paid, 0) AS total_paid,

    (pd.net_pay - COALESCE(pay.total_paid, 0))
        AS pending_amount,

    COALESCE(pay.pending_transactions, 0)
        AS pending_transactions

FROM payroll_detail pd

JOIN employee e
    ON pd.employee_id = e.employee_id

JOIN payroll pr
    ON pd.payroll_id = pr.payroll_id

LEFT JOIN (
    SELECT
        payroll_detail_id,

        SUM(
            CASE
                WHEN payment_status = 'paid'
                THEN amount
                ELSE 0
            END
        ) AS total_paid,

        SUM(
            CASE
                WHEN payment_status = 'pending'
                THEN 1
                ELSE 0
            END
        ) AS pending_transactions

    FROM payment
    GROUP BY payroll_detail_id
) pay
    ON pd.payroll_detail_id = pay.payroll_detail_id

WHERE pd.net_pay > COALESCE(pay.total_paid, 0)

ORDER BY pr.payroll_month DESC;

-- 5. Department-wise Payroll Report

SELECT
    d.department_name,
    COUNT(DISTINCT e.employee_id) AS total_employees,
    COUNT(DISTINCT pd.payroll_detail_id) AS total_payroll_records,
    COALESCE(SUM(pd.gross_pay), 0) AS total_gross_pay,
    COALESCE(SUM(pd.total_deduction), 0) AS total_deductions,
    COALESCE(SUM(pd.net_pay), 0) AS total_net_pay

FROM department d

LEFT JOIN employee e
    ON d.department_id = e.department_id

LEFT JOIN payroll_detail pd
    ON e.employee_id = pd.employee_id

GROUP BY
    d.department_id,
    d.department_name

ORDER BY total_net_pay DESC;

-- 6. Payment Status Summary Report

SELECT
    payment_status,
    COUNT(payment_id) AS total_transactions,
    COALESCE(SUM(amount), 0) AS total_amount

FROM payment

GROUP BY payment_status

ORDER BY payment_status;
