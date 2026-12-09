# PeoplePay — Member 1: Employee, Department, Designation, and History

This is a MySQL starter package for Member 1 of the PeoplePay project.

## Scope

- Employee profiles, contact details, joining dates, and employment status.
- Department and designation records assigned to employees.
- An optional employee manager relationship.
- Department and designation history for each employee through `Employee_History`.

## Technology

- MySQL
- MySQL Workbench
- SQL

## Files

- `database/member1_tables.sql` — creates the Member 1 tables and currently also contains sample inserts, updates, and SELECT practice statements. Review the setup notes before running it.
- `docs/member1_data_dictionary.md` — columns, types, constraints, and meanings for all four tables.
- `docs/member1_relationships.md` — table relationships and cardinality.
- `docs/member1_scope.md` — responsibilities and project scope.
- `docs/member1_setup.md` — MySQL Workbench setup guidance and current SQL file caveats.
- `docs/ER_Diagram_Member1.png` — ER diagram for the four tables.

## Table ownership

Member 1 owns:

1. `Department`
2. `Designation`
3. `Employee`
4. `Employee_History`

`Employee.manager_id` references another employee. `Employee_History` records the employee's department and designation for a date range.

## Team integration

Agree on names, types, key behavior, and relationships with the other members before integration. Other modules should use the agreed `Employee.employee_id` reference for employee-linked records. See `docs/member1_setup.md` for issues to fix before running the current SQL file from top to bottom.
