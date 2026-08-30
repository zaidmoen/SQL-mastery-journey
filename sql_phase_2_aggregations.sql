/*
  SQL Mastery Journey - Phase 2
  Database: MySQL
  Topics: COUNT, SUM, AVG, MIN, MAX, ROUND, COALESCE,
          GROUP BY, HAVING, ORDER BY, LIMIT
*/

-- Allow the complete script to be executed more than once.
DROP TABLE IF EXISTS employees;

CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    department VARCHAR(50) NOT NULL,
    salary DECIMAL(10, 2) NOT NULL,
    city VARCHAR(50),
    hire_date DATE NOT NULL,
    bonus DECIMAL(10, 2),
    is_active BOOLEAN NOT NULL
);

INSERT INTO employees
    (employee_id, full_name, department, salary, city, hire_date, bonus, is_active)
VALUES
    (1,  'Ahmad Khalil',  'IT',        7500,  'Ramallah', '2022-01-15', 1000, TRUE),
    (2,  'Sara Ali',      'HR',        5200,  'Nablus',   '2021-06-10', NULL, TRUE),
    (3,  'Omar Hasan',    'IT',        9200,  'Hebron',   '2020-03-20', 1500, TRUE),
    (4,  'Lina Samir',    'Finance',   6800,  'Ramallah', '2023-02-01', 800,  TRUE),
    (5,  'Mohammed Zaid', 'Sales',     4800,  'Jenin',    '2022-11-11', NULL, FALSE),
    (6,  'Alaa Nasser',   'IT',        6100,  'Nablus',   '2024-01-05', 500,  TRUE),
    (7,  'Rania Mahmoud', 'HR',        5500,  'Ramallah', '2019-08-17', NULL, FALSE),
    (8,  'Yousef Saleh',  'Finance',   8100,  'Hebron',   '2021-12-30', 1200, TRUE),
    (9,  'Aya Ibrahim',   'Sales',     5900,  'Ramallah', '2023-07-14', 600,  TRUE),
    (10, 'Khaled Jamal',  'IT',        10000, 'Jenin',    '2018-04-25', 2000, TRUE),
    (11, 'Noor Adel',     'Marketing', 6300,  NULL,       '2022-09-09', NULL, TRUE),
    (12, 'Adam Sami',     'Sales',     7000,  'Nablus',   '2020-10-10', 900,  TRUE);


-- Question 1:
-- Return one summary row containing:
--   1. The total number of employees.
--   2. The number of employees who have a bonus.
--   3. The average salary rounded to two decimal places.
--   4. The lowest salary.
--   5. The highest salary.
SELECT
    COUNT(*) AS total_employees,
    COUNT(bonus) AS employees_with_bonus,
    ROUND(AVG(salary), 2) AS average_salary,
    MIN(salary) AS lowest_salary,
    MAX(salary) AS highest_salary
FROM employees;


-- Question 2:
-- For each department, display:
--   1. The department name.
--   2. The number of employees.
--   3. The total salaries.
--   4. The average salary rounded to two decimal places.
-- Order the departments from the highest average salary to the lowest.
SELECT
    department,
    COUNT(*) AS employee_count,
    SUM(salary) AS total_salaries,
    ROUND(AVG(salary), 2) AS average_salary
FROM employees
GROUP BY department
ORDER BY average_salary DESC;


-- Question 3:
-- Display the number of employees in each known city.
-- Exclude rows where the city is NULL, then order the cities from the
-- highest employee count to the lowest. If counts are equal, order the
-- city names alphabetically.
SELECT
    city,
    COUNT(*) AS employee_count
FROM employees
WHERE city IS NOT NULL
GROUP BY city
ORDER BY employee_count DESC, city ASC;


-- Question 4:
-- For each department, display:
--   1. The number of employees who have a bonus.
--   2. The total bonuses.
--   3. The average bonus rounded to two decimal places.
-- Display 0 instead of NULL when a department has no bonuses, and order
-- the departments alphabetically.
SELECT
    department,
    COUNT(bonus) AS employees_with_bonus,
    COALESCE(SUM(bonus), 0) AS total_bonuses,
    COALESCE(ROUND(AVG(bonus), 2), 0) AS average_bonus
FROM employees
GROUP BY department
ORDER BY department ASC;


-- Question 5:
-- Display departments that contain at least two active employees.
-- For each qualifying department, return the active employee count and
-- their average salary rounded to two decimal places. Order the results
-- from the highest average active salary to the lowest.
SELECT
    department,
    COUNT(*) AS active_employee_count,
    ROUND(AVG(salary), 2) AS average_active_salary
FROM employees
WHERE is_active = TRUE
GROUP BY department
HAVING COUNT(*) >= 2
ORDER BY average_active_salary DESC;


-- Question 6 - Comprehensive Challenge:
-- Consider only employees who are active, earn at least 5500, and have a
-- known city. Group the qualifying employees by department and display:
--   1. The employee count.
--   2. The total salaries.
--   3. The average salary rounded to two decimal places.
--   4. The number of employees who have a bonus.
--   5. The total bonuses, displaying 0 instead of NULL.
-- Keep only departments with at least two qualifying employees, order them
-- from the highest average salary to the lowest, and return the first three.
SELECT
    department,
    COUNT(*) AS employee_count,
    SUM(salary) AS total_salaries,
    ROUND(AVG(salary), 2) AS average_salary,
    COUNT(bonus) AS employees_with_bonus,
    COALESCE(SUM(bonus), 0) AS total_bonuses
FROM employees
WHERE is_active = TRUE
  AND salary >= 5500
  AND city IS NOT NULL
GROUP BY department
HAVING COUNT(*) >= 2
ORDER BY average_salary DESC
LIMIT 3;
