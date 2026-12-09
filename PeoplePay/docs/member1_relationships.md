# Member 1 — Table Relationships

## Relationships

1. **Department to Employee:** one department can have zero or many employees; each employee must reference one department.
2. **Designation to Employee:** one designation can be assigned to zero or many employees; each employee must reference one designation.
3. **Employee to Employee (manager):** one manager can have zero or many direct reports; each employee can have zero or one manager. `manager_id` is nullable and references `Employee.employee_id`.
4. **Employee to Employee_History:** one employee can have zero or many history records; each history record must reference one employee.
5. **Department to Employee_History:** one department can appear in zero or many history records; each history record references one department.
6. **Designation to Employee_History:** one designation can appear in zero or many history records; each history record references one designation.

## ER diagram cardinality

- `Department (1) — (0..many) Employee`
- `Designation (1) — (0..many) Employee`
- `Employee manager (0..1) — (0..many) Employee report`
- `Employee (1) — (0..many) Employee_History`
- `Department (1) — (0..many) Employee_History`
- `Designation (1) — (0..many) Employee_History`

The employee-side department and designation references are mandatory because those columns are `NOT NULL`. A manager is optional because `manager_id` allows NULL. History dates are stored in `Employee_History`; the schema does not enforce non-overlapping date ranges or exactly one open history record per employee.

See [`ER_Diagram_Member1.png`](ER_Diagram_Member1.png) for the diagram.
