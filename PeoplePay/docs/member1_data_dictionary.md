# Member 1 — Data Dictionary

This dictionary describes the four tables defined in `database/member1_tables.sql`.

## Department

| Column | MySQL type | Constraint | Meaning |
|---|---|---|---|
| `department_id` | INT | Primary key, auto increment | Unique department identifier |
| `department_name` | VARCHAR(100) | NOT NULL, UNIQUE | Department name |
| `description` | VARCHAR(255) | Nullable | Short department description |

## Designation

| Column | MySQL type | Constraint | Meaning |
|---|---|---|---|
| `designation_id` | INT | Primary key, auto increment | Unique designation identifier |
| `designation_name` | VARCHAR(100) | NOT NULL, UNIQUE | Job title or designation |
| `description` | VARCHAR(255) | Nullable | Short role description |

## Employee

| Column | MySQL type | Constraint | Meaning |
|---|---|---|---|
| `employee_id` | INT | Primary key, auto increment | Unique employee identifier |
| `employee_code` | VARCHAR(30) | NOT NULL, UNIQUE | Organization employee code |
| `first_name` | VARCHAR(80) | NOT NULL | Employee first name |
| `last_name` | VARCHAR(80) | NOT NULL | Employee last name |
| `email` | VARCHAR(254) | NOT NULL, UNIQUE | Employee email address |
| `phone` | VARCHAR(25) | Nullable | Employee contact number |
| `joining_date` | DATE | NOT NULL | Date the employee joined |
| `employment_status` | ENUM | NOT NULL, default `active` | Current employment status |
| `department_id` | INT | NOT NULL, foreign key | Employee's department |
| `designation_id` | INT | NOT NULL, foreign key | Employee's designation |
| `manager_id` | INT | Nullable, self-referencing foreign key | Employee's reporting manager |

The allowed `employment_status` values are `active`, `inactive`, `on_leave`, and `terminated`.

## Employee_History

| Column | MySQL type | Constraint | Meaning |
|---|---|---|---|
| `history_id` | INT | Primary key, auto increment | Unique employment history record identifier |
| `employee_id` | INT | NOT NULL, foreign key | Employee associated with this history record |
| `department_id` | INT | NOT NULL, foreign key | Department recorded for this period |
| `designation_id` | INT | NOT NULL, foreign key | Designation recorded for this period |
| `start_date` | DATE | NOT NULL | Start of the recorded period |
| `end_date` | DATE | Nullable | End of the recorded period; NULL can indicate the current period |

## Key and deletion behavior

- `department_id`, `designation_id`, `employee_id`, and `history_id` are auto-incrementing surrogate primary keys in their respective tables.
- `Employee.department_id` and `Employee.designation_id` are required. Updates to referenced IDs cascade; deleting a referenced department or designation is restricted.
- `Employee.manager_id` may be NULL. Manager ID updates cascade, and deleting a manager sets direct reports' `manager_id` to NULL.
- `Employee_History` foreign keys are required. The SQL does not specify update or delete actions for these constraints, so InnoDB's default restrictive behavior applies.
- The schema does not define a uniqueness rule on an employee's history dates or prevent overlapping history periods.
