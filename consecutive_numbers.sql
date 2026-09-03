-- LeetCode 180: Consecutive Numbers
-- Returns every value that appears at least three times in consecutive rows.
-- Consecutive order is determined by the auto-incrementing id column.

/*
Logs table structure:

+-------------+---------+
| Column Name | Type    |
+-------------+---------+
| id          | int     |
| num         | varchar |
+-------------+---------+

- id is the primary key.
- id is an auto-increment column starting from 1.

Example input:

+----+-----+
| id | num |
+----+-----+
| 1  | 1   |
| 2  | 1   |
| 3  | 1   |
| 4  | 2   |
| 5  | 1   |
| 6  | 2   |
| 7  | 2   |
+----+-----+

Expected output:

+-----------------+
| ConsecutiveNums |
+-----------------+
| 1               |
+-----------------+

Explanation:
The value 1 appears in three consecutive rows with ids 1, 2, and 3.
*/

SELECT DISTINCT l1.num AS ConsecutiveNums
FROM Logs AS l1
JOIN Logs AS l2
    ON l2.id = l1.id + 1
   AND l2.num = l1.num
JOIN Logs AS l3
    ON l3.id = l1.id + 2
   AND l3.num = l1.num;
