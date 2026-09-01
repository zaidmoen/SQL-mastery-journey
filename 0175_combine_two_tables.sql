/*
  LeetCode 175 - Combine Two Tables
  Difficulty: Easy
  Database: MySQL
  Main concept: LEFT JOIN

  Table: Person
  +------------+--------------+------------------------------+
  | Column     | Type         | Key / Meaning                |
  +------------+--------------+------------------------------+
  | personId   | INT          | Primary Key                  |
  | lastName   | VARCHAR      | Person's last name           |
  | firstName  | VARCHAR      | Person's first name          |
  +------------+--------------+------------------------------+

  Table: Address
  +------------+--------------+------------------------------+
  | Column     | Type         | Key / Meaning                |
  +------------+--------------+------------------------------+
  | addressId  | INT          | Primary Key                  |
  | personId   | INT          | References Person.personId   |
  | city       | VARCHAR      | Person's city                |
  | state      | VARCHAR      | Person's state               |
  +------------+--------------+------------------------------+

  Relationship used by the JOIN:

  Person.personId (PK)  <-------->  Address.personId

  Problem summary:
  Return every person with their first name, last name, city, and state.
  A person must still appear when no matching address exists; city and state
  should then remain NULL.

  Approach:
  1. Person is the required table, so place it on the left.
  2. Match Person and Address using personId.
  3. LEFT JOIN preserves every Person row.
  4. Missing Address columns automatically become NULL.
*/

SELECT
    p.firstName,
    p.lastName,
    a.city,
    a.state
FROM Person AS p
LEFT JOIN Address AS a
    ON p.personId = a.personId;

/*
  Why not INNER JOIN?
  INNER JOIN would remove people who do not have a matching address.

  Key rule:
  LEFT JOIN = all rows from the left table + matching rows from the right.
*/
