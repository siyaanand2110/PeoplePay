# Member 1 — Running the SQL in MySQL Workbench

## Before running the file

`database/member1_tables.sql` currently contains table creation, sample inserts, updates, and SELECT practice queries. It is not a DDL-only setup script. Review it before execution and use a disposable development schema because it writes sample records and changes employee data.

The current file also has execution issues to correct before running it from top to bottom:

- `IINSERT INTO Department` has an extra `I` and causes a syntax error.
- The sample data inserts `EMP011` twice with the same unique employee code and email, so the later insert conflicts.
- The script begins with unconditional `CREATE SCHEMA peoplepay;`; rerunning it after the schema exists can fail.

These are observations about the current SQL file; this document does not change the SQL script.

## Setup steps

1. Open MySQL Workbench and connect to your local MySQL server.
2. Open `database/member1_tables.sql` and review the statements before execution.
3. Confirm the target schema name is `peoplepay`; use a disposable database for the sample writes.
4. Correct the issues listed above, or run only the table-creation statements if you need to inspect the schema without sample data.
5. Execute the reviewed statements using the lightning button.
6. Refresh the Schemas panel and expand `peoplepay` → `Tables`.
7. Confirm that `Department`, `Designation`, `Employee`, and `Employee_History` exist.
8. Inspect each table's columns, primary keys, nullability, and foreign keys. Check the employee manager self-reference and the three foreign keys in `Employee_History`.

## Before team integration

- Share the reviewed schema with all members.
- Members 2 and 3 should use the agreed `Employee.employee_id` reference for employee-linked records.
- Agree on table names, column names, types, and delete behavior before creating dependent foreign keys.
- Run the final combined schema on a clean database and review the results.
