# Member 1 — Scope and Responsibilities

## Project-description items covered

### Employee Profiles

The `Employee` table stores:

- Employee ID and organization employee code
- First and last name
- Email and phone contact details
- Joining date and employment status (`active`, `inactive`, `on_leave`, or `terminated`)
- Required department and designation references
- Optional reporting manager reference

### Departments and Designations

- `Department` stores unique department names and optional descriptions.
- `Designation` stores unique role names and optional descriptions.
- Each employee is assigned to one department and one designation.

### Reporting Structure

- `Employee.manager_id` optionally references another row in `Employee`.
- One employee can manage multiple direct reports; a report can have no manager or one manager.

### Employment History

- `Employee_History` records an employee's department and designation over a start and optional end date.
- Each history record references one employee, one department, and one designation.
- The schema stores the dates but does not enforce consecutive, non-overlapping, or complete history periods.

## Member 1 deliverables

1. Define the `Department`, `Designation`, `Employee`, and `Employee_History` tables.
2. Confirm primary keys, foreign keys, nullability, and delete behavior in MySQL Workbench.
3. Coordinate table and column names with Members 2, 3, and 4.
4. Maintain the Member 1 data dictionary, relationship notes, and ER diagram.
5. Write and execute the SQL practice queries assigned by the teacher.

## Deliberately not included

This package does not define attendance, leave requests, salary, payroll, payslip, payment, authentication, web application, or analytics tables. Those belong to other project modules or team integration.
