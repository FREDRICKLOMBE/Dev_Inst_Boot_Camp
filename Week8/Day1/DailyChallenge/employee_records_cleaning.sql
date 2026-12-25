-- Week 8, Day 1 - Daily Challenge
-- Cleaning and Transforming Employee Record Data with SQL (SQLite)
--
-- The raw table (employees) is never changed. All cleaning is done in
-- employees_clean, so every fix can be compared with the original.
-- The script can be run again from the top at any time.
--
-- Run it in a new, empty database: it replaces any table called employees,
-- including the one imported for the Exercises XP.

-- ============================================================
-- SETUP: raw data from the challenge
-- ============================================================

DROP VIEW IF EXISTS employees_analysis;
DROP TABLE IF EXISTS employees_clean;
DROP TABLE IF EXISTS employees;

CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(50),
    salary DECIMAL(10, 2),
    hire_date VARCHAR(20),
    department VARCHAR(50)
);

INSERT INTO employees (employee_id, employee_name, salary, hire_date, department) VALUES
(1, 'Amy West', 60000.00, '2021-01-15', 'HR'),
(2, 'Ivy Lee', 75000.50, '2020-05-22', 'Sales'),
(3, 'joe smith', 80000.75, '2019-08-10', 'Marketing'),
(4, 'John White', 90000.00, '2020-11-05', 'Finance'),
(5, 'Jane Hill', 55000.25, '2022-02-28', 'IT'),
(6, 'Dave West', 72000.00, '2020-03-12', 'Marketing'),
(7, 'Fanny Lee', 85000.50, '2018-06-25', 'Sales'),
(8, 'Amy Smith', 95000.25, '2019-11-30', 'Finance'),
(9, 'Ivy Hill', 62000.75, '2021-07-18', 'IT'),
(10, 'Joe White', 78000.00, '2022-04-05', 'Marketing'),
(11, 'John Lee', 68000.50, '2018-12-10', 'HR'),
(12, 'Jane West', 89000.25, '2017-09-15', 'Sales'),
(13, 'Dave Smith', 60000.75, '2022-01-08', NULL),
(14, 'Fanny White', 72000.00, '2019-04-22', 'IT'),
(15, 'Amy Hill', 84000.50, '2020-08-17', 'Marketing'),
(16, 'Ivy West', 92000.25, '2021-02-03', 'Finance'),
(17, 'Joe Lee', 58000.75, '2018-05-28', 'IT'),
(18, 'John Smith', 77000.00, '2019-10-10', 'HR'),
(19, 'Jane Hill', 81000.50, '2022-03-15', 'Sales'),
(20, 'Dave White', 70000.25, '2017-12-20', 'Marketing');

-- ============================================================
-- TASK 4 (done first): Appropriate data types
-- ============================================================
-- SQLite has no separate DATE storage type. Dates are kept as YYYY-MM-DD,
-- and the CHECK rule rejects anything that is not a real date in that form.

-- Look for dates that cannot be converted.
-- Result: no rows, so all 20 dates are valid.
SELECT employee_id, hire_date
FROM employees
WHERE hire_date IS NULL OR DATE(hire_date) IS NOT hire_date;

CREATE TABLE employees_clean (
    employee_id   INTEGER PRIMARY KEY,
    employee_name VARCHAR(50)    NOT NULL,
    salary        DECIMAL(10, 2) NOT NULL CHECK (salary > 0),
    hire_date     DATE           NOT NULL CHECK (DATE(hire_date) IS hire_date),
    department    VARCHAR(50)
);

INSERT INTO employees_clean (employee_id, employee_name, salary, hire_date, department)
SELECT employee_id, employee_name, ROUND(salary, 2), DATE(hire_date), department
FROM employees;

-- ============================================================
-- TASK 1: Missing values
-- ============================================================

-- Count missing values (NULL or empty) in each column.
-- Result: 1 missing department, nothing else.
SELECT
    SUM(COALESCE(TRIM(employee_name), '') = '') AS missing_name,
    SUM(salary IS NULL)                         AS missing_salary,
    SUM(COALESCE(TRIM(hire_date), '') = '')     AS missing_hire_date,
    SUM(COALESCE(TRIM(department), '') = '')    AS missing_department
FROM employees_clean;

-- Result: employee 13, Dave Smith.
SELECT * FROM employees_clean WHERE COALESCE(TRIM(department), '') = '';

-- Label the department "Unknown". The rest of the row is valid, so it is
-- kept, and guessing a real department would add false information.
UPDATE employees_clean
SET department = 'Unknown'
WHERE COALESCE(TRIM(department), '') = '';

-- ============================================================
-- TASK 3: Structural issues
-- ============================================================

-- Remove spaces at the start and end of text.
UPDATE employees_clean
SET employee_name = TRIM(employee_name),
    department    = TRIM(department);

-- Find names not written as "First Last".
-- Result: employee 3, "joe smith".
SELECT employee_id, employee_name
FROM employees_clean
WHERE employee_name <>
      UPPER(SUBSTR(employee_name, 1, 1))
      || LOWER(SUBSTR(employee_name, 2, INSTR(employee_name, ' ') - 1))
      || UPPER(SUBSTR(employee_name, INSTR(employee_name, ' ') + 1, 1))
      || LOWER(SUBSTR(employee_name, INSTR(employee_name, ' ') + 2));

-- Rewrite every "first last" name with capital initials.
-- This works because all names here are exactly two words.
UPDATE employees_clean
SET employee_name =
      UPPER(SUBSTR(employee_name, 1, 1))
      || LOWER(SUBSTR(employee_name, 2, INSTR(employee_name, ' ') - 1))
      || UPPER(SUBSTR(employee_name, INSTR(employee_name, ' ') + 1, 1))
      || LOWER(SUBSTR(employee_name, INSTR(employee_name, ' ') + 2))
WHERE INSTR(employee_name, ' ') > 0;

-- Check that each department has only one spelling.
-- Result: Finance 3, HR 3, IT 4, Marketing 5, Sales 4, Unknown 1.
SELECT department, COUNT(*) AS employee_count
FROM employees_clean
GROUP BY department
ORDER BY department;

-- ============================================================
-- TASK 2: Duplicate rows
-- ============================================================
-- This comes after the text fixes, so that "joe smith" and "Joe Smith"
-- would be recognised as the same name.

-- Full duplicates: everything matches except the id.
-- Result: no rows.
SELECT employee_name, salary, hire_date, department, COUNT(*) AS copies
FROM employees_clean
GROUP BY employee_name, salary, hire_date, department
HAVING COUNT(*) > 1;

-- Repeated names, checked by eye.
-- Result: Jane Hill appears twice (ids 5 and 19), but the salary, hire date
-- and department all differ. They are treated as two people and both kept.
SELECT *
FROM employees_clean
WHERE employee_name IN (
    SELECT employee_name FROM employees_clean GROUP BY employee_name HAVING COUNT(*) > 1
)
ORDER BY employee_name, employee_id;

-- Delete full duplicates, keeping the lowest id.
-- Result: 0 rows deleted. It is included so the script also works on new data.
DELETE FROM employees_clean
WHERE employee_id NOT IN (
    SELECT MIN(employee_id)
    FROM employees_clean
    GROUP BY employee_name, salary, hire_date, department
);

-- ============================================================
-- TASK 5: Outliers
-- ============================================================
-- IQR method: a salary is an outlier if it is more than 1.5 x IQR below the
-- first quartile (Q1) or above the third quartile (Q3).

-- Result: Q1 = 66,500.56 and Q3 = 84,250.50, so the limits are 39,875.66 and
-- 110,875.41. Salaries run from 55,000.25 to 95,000.25, so there are no
-- outliers and nothing is removed.
WITH ranked AS (
    SELECT salary,
           ROW_NUMBER() OVER (ORDER BY salary) AS rn,
           COUNT(*) OVER () AS n
    FROM employees_clean
),
quartiles AS (
    SELECT
        MAX(CASE WHEN rn = CAST(1 + 0.25 * (n - 1) AS INT) THEN salary END) AS q1_low,
        MAX(CASE WHEN rn = CAST(1 + 0.25 * (n - 1) AS INT) + 1 THEN salary END) AS q1_high,
        MAX(0.25 * (n - 1) - CAST(0.25 * (n - 1) AS INT)) AS q1_part,
        MAX(CASE WHEN rn = CAST(1 + 0.75 * (n - 1) AS INT) THEN salary END) AS q3_low,
        MAX(CASE WHEN rn = CAST(1 + 0.75 * (n - 1) AS INT) + 1 THEN salary END) AS q3_high,
        MAX(0.75 * (n - 1) - CAST(0.75 * (n - 1) AS INT)) AS q3_part
    FROM ranked
),
bounds AS (
    SELECT q1_low + q1_part * (q1_high - q1_low) AS q1,
           q3_low + q3_part * (q3_high - q3_low) AS q3
    FROM quartiles
)
SELECT
    ROUND(q1, 2)                   AS q1,
    ROUND(q3, 2)                   AS q3,
    ROUND(q1 - 1.5 * (q3 - q1), 2) AS lower_limit,
    ROUND(q3 + 1.5 * (q3 - q1), 2) AS upper_limit,
    (SELECT MIN(salary) FROM employees_clean) AS lowest_salary,
    (SELECT MAX(salary) FROM employees_clean) AS highest_salary,
    (SELECT COUNT(*) FROM employees_clean
     WHERE salary < q1 - 1.5 * (q3 - q1)
        OR salary > q3 + 1.5 * (q3 - q1)) AS outlier_count
FROM bounds;

-- Hire dates in the future would also be errors.
-- Result: no rows.
SELECT employee_id, employee_name, hire_date
FROM employees_clean
WHERE hire_date > DATE('now');

-- ============================================================
-- TASK 6: Standardize and normalize
-- ============================================================
-- salary_scaled is min-max normalization: 0 is the lowest salary and 1 is
-- the highest. It is a view, so the real salary stays unchanged and the
-- scaled values update if the data changes.

CREATE VIEW employees_analysis AS
SELECT
    employee_id,
    employee_name,
    department,
    hire_date,
    CAST(STRFTIME('%Y', hire_date) AS INTEGER) AS hire_year,
    salary,
    ROUND(1.0 * (salary - MIN(salary) OVER ())
          / NULLIF(MAX(salary) OVER () - MIN(salary) OVER (), 0), 4) AS salary_scaled
FROM employees_clean;

-- ============================================================
-- FINAL CHECKS
-- ============================================================

-- What changed compared with the raw table?
-- Result: 2 rows, employee 3 (name) and employee 13 (department).
SELECT r.employee_id,
       r.employee_name AS raw_name,       c.employee_name AS clean_name,
       r.department    AS raw_department, c.department    AS clean_department
FROM employees AS r
JOIN employees_clean AS c ON c.employee_id = r.employee_id
WHERE r.employee_name IS NOT c.employee_name
   OR r.department    IS NOT c.department
   OR r.hire_date     IS NOT c.hire_date
   OR r.salary        IS NOT c.salary;

-- The cleaned dataset, ready for analysis (20 rows).
SELECT * FROM employees_analysis ORDER BY employee_id;
