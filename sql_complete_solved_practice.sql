/*
  SQL MASTERY JOURNEY - COMPLETE SOLVED PRACTICE
  Database: MySQL 8.4+

  Covered topics:
    1. Relational schema, primary keys, and foreign keys
    2. Aggregate functions, GROUP BY, and HAVING
    3. INNER JOIN, LEFT JOIN, RIGHT JOIN, SELF JOIN, and multi-table JOIN
    4. Scalar, list, correlated, EXISTS, NOT EXISTS, and derived subqueries
    5. Subquery versus JOIN
    6. UNION, UNION ALL, INTERSECT, and EXCEPT
    7. Transactions, COMMIT, ROLLBACK, SAVEPOINT, and ACID

  Each question is immediately followed by its solved query.
*/


-- =========================================================
-- SECTION 0: DATABASE SETUP
-- =========================================================

-- Drop child tables before parent tables to satisfy foreign-key rules.
DROP TABLE IF EXISTS employee_projects;
DROP TABLE IF EXISTS projects;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;
DROP TABLE IF EXISTS accounts;


CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(50) NOT NULL UNIQUE,
    location VARCHAR(50) NOT NULL
);

CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    salary DECIMAL(10, 2) NOT NULL,
    bonus DECIMAL(10, 2),
    is_active BOOLEAN NOT NULL,
    department_id INT,
    manager_id INT,

    CONSTRAINT fk_employee_department
        FOREIGN KEY (department_id)
        REFERENCES departments(department_id)
        ON DELETE SET NULL,

    CONSTRAINT fk_employee_manager
        FOREIGN KEY (manager_id)
        REFERENCES employees(employee_id)
        ON DELETE SET NULL
);

CREATE TABLE projects (
    project_id INT PRIMARY KEY,
    project_name VARCHAR(100) NOT NULL UNIQUE,
    owning_department_id INT NOT NULL,
    is_active BOOLEAN NOT NULL,

    CONSTRAINT fk_project_department
        FOREIGN KEY (owning_department_id)
        REFERENCES departments(department_id)
);

-- This junction table implements the many-to-many relationship between
-- employees and projects. Its composite primary key prevents duplicate
-- assignments of the same employee to the same project.
CREATE TABLE employee_projects (
    employee_id INT NOT NULL,
    project_id INT NOT NULL,
    project_role VARCHAR(50) NOT NULL,
    weekly_hours INT NOT NULL,

    PRIMARY KEY (employee_id, project_id),

    CONSTRAINT fk_assignment_employee
        FOREIGN KEY (employee_id)
        REFERENCES employees(employee_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_assignment_project
        FOREIGN KEY (project_id)
        REFERENCES projects(project_id)
        ON DELETE CASCADE
);

CREATE TABLE accounts (
    account_id INT PRIMARY KEY,
    owner_name VARCHAR(100) NOT NULL,
    balance DECIMAL(12, 2) NOT NULL,
    CONSTRAINT chk_nonnegative_balance CHECK (balance >= 0)
);


INSERT INTO departments
    (department_id, department_name, location)
VALUES
    (1, 'IT',        'Ramallah'),
    (2, 'HR',        'Nablus'),
    (3, 'Finance',   'Ramallah'),
    (4, 'Sales',     'Jenin'),
    (5, 'Marketing', 'Hebron'),
    (6, 'Legal',     'Ramallah');

-- Managers are inserted first because manager_id references employees.
INSERT INTO employees
    (employee_id, full_name, salary, bonus, is_active, department_id, manager_id)
VALUES
    (1,  'Ahmad Khalil',  7500, 1000, TRUE,  1, NULL),
    (2,  'Sara Ali',      5200, NULL, TRUE,  2, NULL),
    (4,  'Lina Samir',    6800, 800,  TRUE,  3, NULL),
    (5,  'Mohammed Zaid', 4800, NULL, FALSE, 4, NULL),
    (11, 'Noor Adel',     6300, NULL, TRUE,  5, NULL),
    (13, 'Rami Hamed',    5000, NULL, TRUE,  NULL, NULL);

INSERT INTO employees
    (employee_id, full_name, salary, bonus, is_active, department_id, manager_id)
VALUES
    (3,  'Omar Hasan',    9200, 1500, TRUE,  1, 1),
    (6,  'Alaa Nasser',   6100, 500,  TRUE,  1, 1),
    (7,  'Rania Mahmoud', 5500, NULL, FALSE, 2, 2),
    (8,  'Yousef Saleh',  8100, 1200, TRUE,  3, 4),
    (9,  'Aya Ibrahim',   5900, 600,  TRUE,  4, 5),
    (10, 'Khaled Jamal', 10000, 2000, TRUE, 1, 1),
    (12, 'Adam Sami',     7000, 900,  TRUE,  4, 5);

INSERT INTO projects
    (project_id, project_name, owning_department_id, is_active)
VALUES
    (101, 'Cloud Migration',    1, TRUE),
    (102, 'Recruitment Portal', 2, TRUE),
    (103, 'Budget Dashboard',   3, FALSE),
    (104, 'CRM Upgrade',        4, TRUE),
    (105, 'Compliance Audit',   6, TRUE);

INSERT INTO employee_projects
    (employee_id, project_id, project_role, weekly_hours)
VALUES
    (1,  101, 'Lead',          40),
    (3,  101, 'Developer',     30),
    (6,  101, 'Developer',     25),
    (10, 101, 'Architect',     10),
    (2,  102, 'Lead',          20),
    (7,  102, 'Coordinator',   15),
    (4,  103, 'Lead',          30),
    (8,  103, 'Analyst',       25),
    (5,  104, 'Lead',          20),
    (9,  104, 'Sales Analyst', 15),
    (12, 104, 'Developer',     25);

INSERT INTO accounts
    (account_id, owner_name, balance)
VALUES
    (1, 'Ahmad Khalil', 5000),
    (2, 'Sara Ali',     2500),
    (3, 'Omar Hasan',   7000);


-- =========================================================
-- SECTION 1: AGGREGATE FUNCTIONS
-- =========================================================

-- Aggregate functions summarize multiple rows:
--   COUNT(*)      counts all rows.
--   COUNT(column) counts non-NULL values only.
--   SUM           calculates a total.
--   AVG           calculates an average.
--   MIN / MAX     return the smallest / largest value.


-- Question 1:
-- Return one company-wide summary containing the employee count, number of
-- bonuses, total salaries, average salary, lowest salary, and highest salary.
SELECT
    COUNT(*) AS employee_count,
    COUNT(bonus) AS employees_with_bonus,
    SUM(salary) AS total_salaries,
    ROUND(AVG(salary), 2) AS average_salary,
    MIN(salary) AS lowest_salary,
    MAX(salary) AS highest_salary
FROM employees;


-- Question 2:
-- Display employee statistics for every department, including departments
-- with no employees. COUNT(e.employee_id), not COUNT(*), correctly returns
-- zero for an unmatched department.
SELECT
    d.department_name,
    COUNT(e.employee_id) AS employee_count,
    COALESCE(SUM(e.salary), 0) AS total_salaries,
    COALESCE(ROUND(AVG(e.salary), 2), 0) AS average_salary
FROM departments AS d
LEFT JOIN employees AS e
    ON d.department_id = e.department_id
GROUP BY
    d.department_id,
    d.department_name
ORDER BY average_salary DESC, d.department_name ASC;


-- Question 3:
-- Display departments that have at least two active employees. WHERE filters
-- individual rows before grouping; HAVING filters groups after aggregation.
SELECT
    department_id,
    COUNT(*) AS active_employee_count,
    ROUND(AVG(salary), 2) AS average_active_salary
FROM employees
WHERE is_active = TRUE
  AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 2
ORDER BY average_active_salary DESC;


-- =========================================================
-- SECTION 2: SOLVED JOIN EXERCISES
-- =========================================================

-- JOIN combines related columns horizontally. The ON clause defines how rows
-- match, usually by primary-key-to-foreign-key equality.


-- Question 4 - INNER JOIN:
-- Display active employees who belong to a department.
SELECT
    e.full_name AS employee_name,
    e.salary,
    d.department_name,
    d.location
FROM employees AS e
INNER JOIN departments AS d
    ON e.department_id = d.department_id
WHERE e.is_active = TRUE
ORDER BY d.department_name ASC, e.salary DESC;


-- Question 5 - LEFT JOIN:
-- Display every employee, including employees with no department.
SELECT
    e.full_name AS employee_name,
    e.salary,
    COALESCE(d.department_name, 'Unassigned') AS department_name
FROM employees AS e
LEFT JOIN departments AS d
    ON e.department_id = d.department_id
ORDER BY department_name ASC, e.full_name ASC;


-- Bonus Join Exercise - RIGHT JOIN:
-- Display every department, including departments with no employees. RIGHT
-- JOIN preserves every row from the table written on its right side. In most
-- real queries, this can be rewritten as a LEFT JOIN by swapping table order.
SELECT
    d.department_name,
    d.location,
    COALESCE(e.full_name, 'No employees') AS employee_name
FROM employees AS e
RIGHT JOIN departments AS d
    ON e.department_id = d.department_id
ORDER BY d.department_name ASC, e.full_name ASC;


-- Question 6 - Unmatched rows:
-- Display departments that have no employees.
SELECT
    d.department_id,
    d.department_name,
    d.location
FROM departments AS d
LEFT JOIN employees AS e
    ON d.department_id = e.department_id
WHERE e.employee_id IS NULL;


-- Question 7 - SELF JOIN:
-- Display every employee and their manager. Both aliases reference employees.
SELECT
    e.full_name AS employee_name,
    COALESCE(m.full_name, 'No manager') AS manager_name,
    e.salary
FROM employees AS e
LEFT JOIN employees AS m
    ON e.manager_id = m.employee_id
ORDER BY manager_name ASC, employee_name ASC;


-- Question 8 - Multi-table JOIN:
-- Display every assignment with its employee, project, department, role, and
-- weekly hours.
SELECT
    p.project_name,
    e.full_name AS employee_name,
    COALESCE(d.department_name, 'Unassigned') AS employee_department,
    ep.project_role,
    ep.weekly_hours
FROM employee_projects AS ep
INNER JOIN employees AS e
    ON ep.employee_id = e.employee_id
INNER JOIN projects AS p
    ON ep.project_id = p.project_id
LEFT JOIN departments AS d
    ON e.department_id = d.department_id
ORDER BY p.project_name ASC, ep.weekly_hours DESC;


-- Question 9 - JOIN with aggregation:
-- Display every project, including projects with no assigned employees.
SELECT
    p.project_name,
    d.department_name AS owning_department,
    COUNT(e.employee_id) AS assigned_employee_count,
    COALESCE(SUM(ep.weekly_hours), 0) AS total_weekly_hours,
    COALESCE(ROUND(AVG(e.salary), 2), 0) AS average_employee_salary
FROM projects AS p
INNER JOIN departments AS d
    ON p.owning_department_id = d.department_id
LEFT JOIN employee_projects AS ep
    ON p.project_id = ep.project_id
LEFT JOIN employees AS e
    ON ep.employee_id = e.employee_id
GROUP BY
    p.project_id,
    p.project_name,
    d.department_name
ORDER BY assigned_employee_count DESC, p.project_name ASC;


-- =========================================================
-- SECTION 3: SOLVED SUBQUERY EXERCISES
-- =========================================================

-- A subquery is a SELECT statement inside another SQL statement.
-- Main forms used below:
--   1. Scalar subquery: returns one value.
--   2. List subquery: returns multiple values for IN / NOT IN.
--   3. Correlated subquery: refers to the current outer row.
--   4. EXISTS / NOT EXISTS: checks whether matching rows exist.
--   5. Derived table: a subquery inside FROM that acts as a temporary table.


-- Question 10 - Scalar subquery:
-- Display employees whose salary is greater than the company average.
SELECT
    full_name,
    salary
FROM employees
WHERE salary > (
    SELECT AVG(salary)
    FROM employees
)
ORDER BY salary DESC;


-- Question 11 - Scalar subquery with MAX:
-- Display the highest-paid employee. Equality preserves salary ties.
SELECT
    full_name,
    salary
FROM employees
WHERE salary = (
    SELECT MAX(salary)
    FROM employees
);


-- Question 12 - Nested scalar subqueries:
-- Display the employee or employees with the second-highest distinct salary.
SELECT
    full_name,
    salary
FROM employees
WHERE salary = (
    SELECT MAX(salary)
    FROM employees
    WHERE salary < (
        SELECT MAX(salary)
        FROM employees
    )
);


-- Question 13 - IN subquery:
-- Display employees who work in departments located in Ramallah.
SELECT
    full_name,
    salary,
    department_id
FROM employees
WHERE department_id IN (
    SELECT department_id
    FROM departments
    WHERE location = 'Ramallah'
)
ORDER BY salary DESC;


-- Question 14 - Safe NOT IN subquery:
-- Display employees who are not managers. NULL must be removed from the inner
-- result because NOT IN combined with NULL can produce UNKNOWN comparisons.
SELECT
    employee_id,
    full_name
FROM employees
WHERE employee_id NOT IN (
    SELECT manager_id
    FROM employees
    WHERE manager_id IS NOT NULL
)
ORDER BY employee_id;


-- Question 15 - EXISTS:
-- Display departments that have at least one employee.
SELECT
    d.department_id,
    d.department_name
FROM departments AS d
WHERE EXISTS (
    SELECT 1
    FROM employees AS e
    WHERE e.department_id = d.department_id
)
ORDER BY d.department_name;


-- Question 16 - NOT EXISTS:
-- Display departments that have no employees.
SELECT
    d.department_id,
    d.department_name
FROM departments AS d
WHERE NOT EXISTS (
    SELECT 1
    FROM employees AS e
    WHERE e.department_id = d.department_id
);


-- Question 17 - Correlated subquery:
-- Display employees who earn more than the average salary of their own
-- department. The inner query is recalculated logically for each outer row.
SELECT
    e.full_name,
    e.salary,
    e.department_id
FROM employees AS e
WHERE e.department_id IS NOT NULL
  AND e.salary > (
      SELECT AVG(e2.salary)
      FROM employees AS e2
      WHERE e2.department_id = e.department_id
  )
ORDER BY e.department_id, e.salary DESC;


-- Question 18 - Correlated MAX subquery:
-- Display the highest-paid employee or employees in each department.
SELECT
    e.full_name,
    e.salary,
    e.department_id
FROM employees AS e
WHERE e.department_id IS NOT NULL
  AND e.salary = (
      SELECT MAX(e2.salary)
      FROM employees AS e2
      WHERE e2.department_id = e.department_id
  )
ORDER BY e.department_id;


-- Question 19 - Scalar subquery in SELECT:
-- Resolve the department name without a JOIN. A scalar subquery must return
-- at most one row for every outer employee.
SELECT
    e.full_name,
    e.salary,
    COALESCE(
        (
            SELECT d.department_name
            FROM departments AS d
            WHERE d.department_id = e.department_id
        ),
        'Unassigned'
    ) AS department_name
FROM employees AS e
ORDER BY e.full_name;


-- Question 20 - Derived table in FROM:
-- First create department summaries, then filter the temporary result to
-- departments whose average salary is at least 7000.
SELECT
    summary.department_id,
    summary.employee_count,
    summary.average_salary
FROM (
    SELECT
        department_id,
        COUNT(*) AS employee_count,
        ROUND(AVG(salary), 2) AS average_salary
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
) AS summary
WHERE summary.average_salary >= 7000
ORDER BY summary.average_salary DESC;


-- Question 21 - Subquery inside HAVING:
-- Display departments whose average salary is greater than the company-wide
-- average salary.
SELECT
    department_id,
    ROUND(AVG(salary), 2) AS department_average_salary
FROM employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING AVG(salary) > (
    SELECT AVG(salary)
    FROM employees
)
ORDER BY department_average_salary DESC;


-- Question 22 - ALL subquery:
-- Display employees who earn more than every employee in HR.
SELECT
    full_name,
    salary
FROM employees
WHERE salary > ALL (
    SELECT salary
    FROM employees
    WHERE department_id = 2
)
ORDER BY salary DESC;


-- Question 23 - ANY subquery:
-- Display employees who earn more than at least one Finance employee.
SELECT
    full_name,
    salary
FROM employees
WHERE salary > ANY (
    SELECT salary
    FROM employees
    WHERE department_id = 3
)
ORDER BY salary DESC;


-- Question 24 - Nested IN subqueries:
-- Display employees assigned to projects owned by departments in Ramallah.
SELECT
    full_name,
    salary
FROM employees
WHERE employee_id IN (
    SELECT ep.employee_id
    FROM employee_projects AS ep
    WHERE ep.project_id IN (
        SELECT p.project_id
        FROM projects AS p
        WHERE p.owning_department_id IN (
            SELECT d.department_id
            FROM departments AS d
            WHERE d.location = 'Ramallah'
        )
    )
)
ORDER BY salary DESC;


-- Question 25 - Correlated EXISTS:
-- Display employees assigned to at least one active project.
SELECT
    e.employee_id,
    e.full_name
FROM employees AS e
WHERE EXISTS (
    SELECT 1
    FROM employee_projects AS ep
    INNER JOIN projects AS p
        ON ep.project_id = p.project_id
    WHERE ep.employee_id = e.employee_id
      AND p.is_active = TRUE
)
ORDER BY e.employee_id;


-- =========================================================
-- SECTION 4: SUBQUERY VERSUS JOIN
-- =========================================================

-- Both solutions below answer the same question:
-- "Display employees working in departments located in Ramallah."


-- Solution A - Subquery:
SELECT
    full_name,
    salary
FROM employees
WHERE department_id IN (
    SELECT department_id
    FROM departments
    WHERE location = 'Ramallah'
);


-- Solution B - JOIN:
SELECT
    e.full_name,
    e.salary,
    d.department_name
FROM employees AS e
INNER JOIN departments AS d
    ON e.department_id = d.department_id
WHERE d.location = 'Ramallah';

-- Practical rule:
--   Use JOIN when related columns from multiple tables are needed.
--   Use a subquery for calculated comparisons, membership, or existence tests.
--   Neither form is automatically faster in every case; use EXPLAIN to inspect
--   the optimizer's execution plan.


-- =========================================================
-- SECTION 5: SET OPERATIONS
-- =========================================================

-- Set operations combine result rows vertically. Every query must return the
-- same number of columns with compatible data types.


-- Question 26 - UNION:
-- Combine IT and Finance employee names and remove duplicates.
SELECT full_name
FROM employees
WHERE department_id = 1

UNION

SELECT full_name
FROM employees
WHERE department_id = 3;


-- Question 27 - UNION ALL:
-- Combine department locations with employee department locations while
-- preserving duplicate values.
SELECT location
FROM departments

UNION ALL

SELECT d.location
FROM employees AS e
INNER JOIN departments AS d
    ON e.department_id = d.department_id;


-- Question 28 - INTERSECT:
-- Return employee IDs that appear in both sets: employees with a bonus and
-- employees whose salary is greater than 7000.
SELECT employee_id
FROM employees
WHERE bonus IS NOT NULL

INTERSECT

SELECT employee_id
FROM employees
WHERE salary > 7000;


-- Question 29 - EXCEPT:
-- Return employee IDs that are not assigned to any project.
SELECT employee_id
FROM employees

EXCEPT

SELECT employee_id
FROM employee_projects;


-- =========================================================
-- SECTION 6: TRANSACTIONS, COMMIT, ROLLBACK, AND SAVEPOINT
-- =========================================================

-- A transaction groups multiple statements into one logical unit of work.
-- COMMIT permanently saves the complete unit. ROLLBACK cancels it.


-- Question 30 - Successful transaction:
-- Transfer 500 from Ahmad's account to Sara's account. Both updates must
-- succeed together.
START TRANSACTION;

UPDATE accounts
SET balance = balance - 500
WHERE account_id = 1;

UPDATE accounts
SET balance = balance + 500
WHERE account_id = 2;

COMMIT;

SELECT *
FROM accounts
ORDER BY account_id;


-- Question 31 - ROLLBACK:
-- Attempt a transfer, then cancel the whole transaction. Balances return to
-- their values at START TRANSACTION.
START TRANSACTION;

UPDATE accounts
SET balance = balance - 1000
WHERE account_id = 2;

UPDATE accounts
SET balance = balance + 1000
WHERE account_id = 3;

ROLLBACK;

SELECT *
FROM accounts
ORDER BY account_id;


-- Question 32 - SAVEPOINT:
-- A SAVEPOINT marks an intermediate position. ROLLBACK TO cancels statements
-- after that point. The final full ROLLBACK below restores every change made
-- by this demonstration.
START TRANSACTION;

UPDATE accounts
SET balance = balance - 200
WHERE account_id = 1;

SAVEPOINT after_debit;

UPDATE accounts
SET balance = balance + 200
WHERE account_id = 2;

ROLLBACK TO after_debit;

-- The debit still exists at this moment because it occurred before SAVEPOINT.
SELECT *
FROM accounts
ORDER BY account_id;

-- Cancel the remaining debit so this demonstration leaves no final change.
ROLLBACK;


-- =========================================================
-- SECTION 7: ACID QUICK REFERENCE
-- =========================================================

/*
  A - ATOMICITY
      All statements in a transaction succeed together or fail together.
      Example: money must not be deducted unless it is also deposited.

  C - CONSISTENCY
      A transaction moves the database from one valid state to another while
      preserving constraints, relationships, and business rules.
      Example: primary keys remain unique and balances cannot be negative.

  I - ISOLATION
      Concurrent transactions should not incorrectly interfere with each
      other. Isolation levels control what one transaction can observe from
      another transaction.

  D - DURABILITY
      After COMMIT succeeds, the changes remain stored even after a crash or
      restart.

  Interview summary:
      Transaction = a logical unit of work.
      COMMIT      = permanently save it.
      ROLLBACK    = cancel it.
      SAVEPOINT   = create a partial rollback position.
      ACID        = Atomicity, Consistency, Isolation, Durability.
*/


-- Final account state after all demonstrations:
-- Only Question 30 was committed. Questions 31 and 32 were rolled back.
SELECT *
FROM accounts
ORDER BY account_id;
