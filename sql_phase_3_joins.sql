/*
  SQL Mastery Journey - Phase 3
  Database: MySQL 8+
  Topics: Primary Keys, Foreign Keys, INNER JOIN, LEFT JOIN,
          RIGHT JOIN, SELF JOIN, multi-table JOIN, JOIN with aggregation,
          and a MySQL FULL OUTER JOIN simulation
*/

-- Drop child tables first so foreign-key constraints do not block the reset.
DROP TABLE IF EXISTS employee_projects;
DROP TABLE IF EXISTS projects;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;


-- =========================================================
-- DATABASE SETUP
-- =========================================================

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


INSERT INTO departments
    (department_id, department_name, location)
VALUES
    (1, 'IT',        'Ramallah'),
    (2, 'HR',        'Nablus'),
    (3, 'Finance',   'Ramallah'),
    (4, 'Sales',     'Jenin'),
    (5, 'Marketing', 'Hebron'),
    (6, 'Legal',     'Ramallah');

-- Insert managers first because employees.manager_id is a self-referencing FK.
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
    (10, 'Khaled Jamal', 10000, 2000, TRUE,  1, 1),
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


-- =========================================================
-- SOLVED JOIN EXERCISES
-- =========================================================

-- Question 1 - INNER JOIN:
-- Display active employees who belong to a department. Return the employee
-- name, salary, department name, and department location. Order by department
-- name alphabetically, then by salary from highest to lowest.
SELECT
    e.full_name AS employee_name,
    e.salary,
    d.department_name,
    d.location AS department_location
FROM employees AS e
INNER JOIN departments AS d
    ON e.department_id = d.department_id
WHERE e.is_active = TRUE
ORDER BY d.department_name ASC, e.salary DESC;


-- Question 2 - LEFT JOIN:
-- Display every employee, including employees who are not assigned to a
-- department. Display "Unassigned" when no matching department exists.
SELECT
    e.employee_id,
    e.full_name AS employee_name,
    e.salary,
    COALESCE(d.department_name, 'Unassigned') AS department_name
FROM employees AS e
LEFT JOIN departments AS d
    ON e.department_id = d.department_id
ORDER BY department_name ASC, e.full_name ASC;


-- Question 3 - LEFT JOIN with GROUP BY:
-- Display every department, including departments that have no employees.
-- Return the department name, location, and employee count. Order from the
-- largest employee count to the smallest.
SELECT
    d.department_name,
    d.location,
    COUNT(e.employee_id) AS employee_count
FROM departments AS d
LEFT JOIN employees AS e
    ON d.department_id = e.department_id
GROUP BY
    d.department_id,
    d.department_name,
    d.location
ORDER BY employee_count DESC, d.department_name ASC;


-- Question 4 - Find unmatched rows:
-- Display departments that currently have no employees.
SELECT
    d.department_id,
    d.department_name,
    d.location
FROM departments AS d
LEFT JOIN employees AS e
    ON d.department_id = e.department_id
WHERE e.employee_id IS NULL;


-- Question 5 - RIGHT JOIN:
-- Display every department and its employees, including departments with no
-- employees. Display "No employees" for an unmatched department.
-- This produces the same preserved side as Question 3, but uses RIGHT JOIN.
SELECT
    d.department_name,
    d.location,
    COALESCE(e.full_name, 'No employees') AS employee_name
FROM employees AS e
RIGHT JOIN departments AS d
    ON e.department_id = d.department_id
ORDER BY d.department_name ASC, e.full_name ASC;


-- Question 6 - SELF JOIN:
-- Display every employee with their manager. Display "No manager" when the
-- employee does not have a manager. Both aliases refer to the employees table.
SELECT
    e.full_name AS employee_name,
    COALESCE(m.full_name, 'No manager') AS manager_name,
    e.salary
FROM employees AS e
LEFT JOIN employees AS m
    ON e.manager_id = m.employee_id
ORDER BY manager_name ASC, employee_name ASC;


-- Question 7 - Multi-table INNER JOIN:
-- Display every project assignment with the project, employee, employee
-- department, role, and weekly hours. Only matched assignments are returned.
SELECT
    p.project_name,
    e.full_name AS employee_name,
    d.department_name AS employee_department,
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


-- Question 8 - JOIN with aggregation:
-- Display every project, including projects with no assigned employees.
-- Return its owning department, assignment count, total weekly hours, and
-- average assigned-employee salary. Display 0 for missing aggregate values.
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


-- Question 9 - Comprehensive LEFT JOIN challenge:
-- Display every department, even departments with no active employees.
-- Return the active employee count, average active salary, and total active
-- employee bonuses. The active condition is inside ON so empty departments
-- are not removed by WHERE.
SELECT
    d.department_name,
    d.location,
    COUNT(e.employee_id) AS active_employee_count,
    COALESCE(ROUND(AVG(e.salary), 2), 0) AS average_active_salary,
    COALESCE(SUM(e.bonus), 0) AS total_active_bonuses
FROM departments AS d
LEFT JOIN employees AS e
    ON d.department_id = e.department_id
   AND e.is_active = TRUE
GROUP BY
    d.department_id,
    d.department_name,
    d.location
ORDER BY active_employee_count DESC, d.department_name ASC;


-- Question 10 - FULL OUTER JOIN simulation for MySQL:
-- MySQL has no native FULL OUTER JOIN. Combine LEFT JOIN and RIGHT JOIN using
-- UNION to return both unmatched employees and unmatched departments.
SELECT
    e.full_name AS employee_name,
    d.department_name
FROM employees AS e
LEFT JOIN departments AS d
    ON e.department_id = d.department_id

UNION

SELECT
    e.full_name AS employee_name,
    d.department_name
FROM employees AS e
RIGHT JOIN departments AS d
    ON e.department_id = d.department_id
ORDER BY department_name ASC, employee_name ASC;
