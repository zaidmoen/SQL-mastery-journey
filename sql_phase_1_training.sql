/*
  SQL Training - Phase 1
  Database: MySQL
  Topics: SELECT, WHERE, DISTINCT, AND, OR, IN, BETWEEN,
          LIKE, NULL, ORDER BY, LIMIT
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
-- Display the full name, department, and salary of every employee.
SELECT full_name, department, salary
FROM employees;


-- Question 2:
-- Display all employees in the IT department, ordered from the highest
-- salary to the lowest salary.
SELECT *
FROM employees
WHERE department = 'IT'
ORDER BY salary DESC;


-- Question 3:
-- Display the full name, salary, and city of active employees whose salary
-- is between 6000 and 9000.
SELECT full_name, salary, city
FROM employees
WHERE is_active = TRUE
  AND salary BETWEEN 6000 AND 9000;


-- Question 4:
-- Display employees located in Ramallah, Nablus, or Jenin who do not work
-- in the HR department.
SELECT *
FROM employees
WHERE city IN ('Ramallah', 'Nablus', 'Jenin')
  AND department <> 'HR';


-- Question 5:
-- Display employees who do not have a bonus, ordered from the earliest
-- hire date to the most recent hire date.
SELECT *
FROM employees
WHERE bonus IS NULL
ORDER BY hire_date ASC;


-- Question 6:
-- Display the full name, salary, and department of employees whose names
-- start with the letter A.
SELECT full_name, salary, department
FROM employees
WHERE full_name LIKE 'A%';


-- Question 7:
-- Display the three highest-paid active employees.
SELECT full_name, salary, department
FROM employees
WHERE is_active = TRUE
ORDER BY salary DESC
LIMIT 3;


-- Question 8:
-- Display employees who satisfy either of these conditions:
--   1. They work in IT and earn more than 7000.
--   2. They work in Finance and earn more than 6500.
SELECT full_name, department, salary
FROM employees
WHERE (department = 'IT' AND salary > 7000)
   OR (department = 'Finance' AND salary > 6500);


-- Question 9:
-- Display active employees located in Ramallah or Nablus.
SELECT full_name, city, is_active
FROM employees
WHERE is_active = TRUE
  AND city IN ('Ramallah', 'Nablus');


-- Question 10:
-- Display active employees who:
--   1. Earn between 5500 and 8500.
--   2. Do not work in HR.
--   3. Have a bonus.
--   4. Have a known city.
-- Order the results by department alphabetically, then by salary from
-- highest to lowest within each department.
SELECT full_name, department, salary, bonus, city
FROM employees
WHERE salary BETWEEN 5500 AND 8500
  AND is_active = TRUE
  AND department <> 'HR'
  AND bonus IS NOT NULL
  AND city IS NOT NULL
ORDER BY department ASC, salary DESC;


-- Question 11 - Comprehensive Challenge:
-- Display up to four unique active employees who:
--   1. Earn between 5500 and 9000.
--   2. Have a bonus and a known city.
--   3. Live in Ramallah, Nablus, or Hebron.
--   4. Do not work in HR.
--   5. Have a name starting with A, or work in Finance.
-- Return full_name, department, salary, city, and bonus. Order the results
-- by department alphabetically, then by salary from highest to lowest.
SELECT DISTINCT
    full_name,
    department,
    salary,
    city,
    bonus
FROM employees
WHERE is_active = TRUE
  AND salary BETWEEN 5500 AND 9000
  AND bonus IS NOT NULL
  AND city IS NOT NULL
  AND city IN ('Ramallah', 'Nablus', 'Hebron')
  AND department <> 'HR'
  AND (
      full_name LIKE 'A%'
      OR department = 'Finance'
  )
ORDER BY department ASC, salary DESC
LIMIT 4;
