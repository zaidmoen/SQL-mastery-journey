/*
  LeetCode 181 - Employees Earning More Than Their Managers
  Difficulty: Easy
  Database: MySQL
  Main concept: SELF JOIN

  Table: Employee
  +------------+--------------+-----------------------------------+
  | Column     | Type         | Key / Meaning                     |
  +------------+--------------+-----------------------------------+
  | id         | INT          | Primary Key                       |
  | name       | VARCHAR      | Employee's name                   |
  | salary     | INT          | Employee's salary                 |
  | managerId  | INT          | References another Employee.id    |
  +------------+--------------+-----------------------------------+

  Self-referencing relationship:

  Employee.managerId  ---------->  Employee.id
       employee                      manager

  The same table is used twice:
    e = employee row
    m = manager row

  Problem summary:
  Return the names of employees whose salary is greater than the salary of
  their manager.

  Approach:
  1. Use Employee as e to represent the employee.
  2. Use Employee again as m to represent the manager.
  3. Match e.managerId with m.id.
  4. Keep rows where the employee salary is greater than the manager salary.
*/

SELECT
    e.name AS Employee
FROM Employee AS e
INNER JOIN Employee AS m
    ON e.managerId = m.id
WHERE e.salary > m.salary;

/*
  Why is this a SELF JOIN?
  Employees and managers are stored in the same table. Different aliases let
  the same table play two logical roles inside one query.

  Employees whose managerId is NULL are naturally excluded by INNER JOIN
  because no matching manager row exists.

  Key relationship:
  e.managerId -> m.id
*/
