-- Week 8, Day 1 - Exercises XP
-- Transforming and Ensuring Data Cleaning with SQL (SQLite)
--
-- Before running: import companies.csv, employees.csv, functions.csv and
-- salaries.csv into SQLite with the delimiter ";" and the first line as
-- column names. The tables must be called companies, employees, functions
-- and salaries. The script can be run again from the top at any time.

-- ============================================================
-- EXERCISE 1: Building a comprehensive dataset
-- ============================================================

DROP TABLE IF EXISTS emp_dataset;
DROP TABLE IF EXISTS df_employee;

-- 1.1 Temporary table joining all four tables.
-- salaries is on the left because it holds one row per employee per month.
CREATE TEMPORARY TABLE emp_dataset AS
SELECT
    s.employee_id,
    s.employee_name,
    s.date,
    s.salary,
    e.`GEN(M_F)`,
    e.age,
    f.function_group,
    c.company_name,
    c.company_city,
    c.company_state,
    c.company_type,
    c.const_site_category
FROM salaries AS s
LEFT JOIN companies AS c ON s.comp_name   = c.company_name
LEFT JOIN functions AS f ON s.func_code   = f.function_code
LEFT JOIN employees AS e ON s.employee_id = e.employee_code_emp;

-- 1.2 to 1.4 Create df_employee with a unique id and a real date.
-- The source dates look like "01/09/2022 00:00" (DD/MM/YYYY). DATE() only
-- reads YYYY-MM-DD and would return NULL, so the text is rearranged first.
CREATE TABLE df_employee AS
SELECT
    employee_id || '_' || DATE(SUBSTR(date, 7, 4) || '-' || SUBSTR(date, 4, 2) || '-' || SUBSTR(date, 1, 2)) AS id,
    DATE(SUBSTR(date, 7, 4) || '-' || SUBSTR(date, 4, 2) || '-' || SUBSTR(date, 1, 2)) AS month_year,
    employee_id,
    employee_name,
    `GEN(M_F)` AS gender,
    age,
    salary || '' AS salary,  -- || '' drops the fixed TEXT type so 2.5 can store real numbers
    function_group,
    company_name,
    company_city,
    company_state,
    company_type,
    const_site_category
FROM emp_dataset;

-- ============================================================
-- EXERCISE 2: Cleaning data for consistency and quality
-- ============================================================

-- 2.1 Look at the new table.
SELECT * FROM df_employee;

-- 2.2 Remove unwanted spaces from the text columns.
UPDATE df_employee
SET id                  = TRIM(id),
    month_year          = TRIM(month_year),
    employee_id         = TRIM(employee_id),
    employee_name       = TRIM(employee_name),
    gender              = TRIM(gender),
    salary              = TRIM(salary),
    function_group      = TRIM(function_group),
    company_name        = TRIM(company_name),
    company_city        = TRIM(company_city),
    company_state       = TRIM(company_state),
    company_type        = TRIM(company_type),
    const_site_category = TRIM(const_site_category);

-- 2.3 Check for NULL and empty values.
SELECT *
FROM df_employee
WHERE id IS NULL                  OR id = ''
   OR month_year IS NULL          OR month_year = ''
   OR employee_id IS NULL         OR employee_id = ''
   OR employee_name IS NULL       OR employee_name = ''
   OR gender IS NULL              OR gender = ''
   OR age IS NULL                 OR age = ''
   OR salary IS NULL              OR salary = ''
   OR function_group IS NULL      OR function_group = ''
   OR company_name IS NULL        OR company_name = ''
   OR company_city IS NULL        OR company_city = ''
   OR company_state IS NULL       OR company_state = ''
   OR company_type IS NULL        OR company_type = ''
   OR const_site_category IS NULL OR const_site_category = '';

-- Count them by column. Only salary and const_site_category have any.
SELECT
    SUM(COALESCE(salary, '') = '')              AS missing_salary,
    SUM(COALESCE(const_site_category, '') = '') AS missing_site_category,
    SUM(COALESCE(month_year, '') = '')          AS missing_month,
    SUM(COALESCE(gender, '') = '')              AS missing_gender,
    SUM(COALESCE(function_group, '') = '')      AS missing_function_group,
    SUM(COALESCE(company_city, '') = '')        AS missing_city
FROM df_employee;

-- Which companies have no site category?
SELECT company_name, company_type, COUNT(*) AS row_count
FROM df_employee
WHERE COALESCE(const_site_category, '') = ''
GROUP BY company_name, company_type;

-- 2.4 Delete the rows with a missing salary.
DELETE FROM df_employee
WHERE salary IS NULL OR salary = '';

-- The blank site categories all belong to offices, which are not
-- construction sites. The value does not apply, so the rows are labelled
-- and kept. Deleting them would remove real employees from the counts.
UPDATE df_employee
SET const_site_category = 'Not applicable'
WHERE const_site_category IS NULL OR const_site_category = '';

-- 2.5 Extra cleaning found while checking the data.

-- Salaries use a decimal comma ("6335,56"). Convert them to numbers.
UPDATE df_employee
SET salary = CAST(REPLACE(salary, ',', '.') AS REAL);

-- Eight rows (six employees, January 2023) have a salary of exactly 1,000,000.
-- The notes supplied with the dataset say these were HR test entries.
SELECT * FROM df_employee WHERE CAST(salary AS REAL) >= 1000000;
DELETE FROM df_employee WHERE CAST(salary AS REAL) >= 1000000;

-- Correct spelling and make the labels consistent.
UPDATE df_employee SET company_city = 'Goiania'           WHERE company_city = 'Goianiaa';
UPDATE df_employee SET company_state = 'Goias'            WHERE company_state = 'GOIAS';
UPDATE df_employee SET company_type = 'Construction Site' WHERE company_type IN ('Construction Sites', 'Construction Site s');
UPDATE df_employee SET const_site_category = 'Commercial' WHERE const_site_category = 'Commerciall';
UPDATE df_employee
SET gender = CASE gender WHEN 'M' THEN 'Male' WHEN 'F' THEN 'Female' ELSE gender END;

-- Remove duplicates: keep one row for each employee and month.
SELECT id, COUNT(*) AS copies
FROM df_employee
GROUP BY id
HAVING COUNT(*) > 1;

DELETE FROM df_employee
WHERE rowid NOT IN (SELECT MIN(rowid) FROM df_employee GROUP BY id);

-- Final check: total_rows and unique_ids must be equal.
-- Result: 7,787 rows and 7,787 unique ids.
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT id) AS unique_ids
FROM df_employee;

-- ============================================================
-- EXERCISE 3: Current employee counts by company
-- ============================================================
-- "Today" means the latest month in the data.

-- 3.1 All companies together.
-- Result: 642 employees in January 2023.
SELECT MAX(month_year) AS latest_month, COUNT(DISTINCT employee_id) AS employee_count
FROM df_employee
WHERE month_year = (SELECT MAX(month_year) FROM df_employee);

-- 3.2 By company.
-- Result: 20 companies. Largest: The Crossings at Falcon Point (107),
-- Regional Hospital (82), The Terraces at Diamond Heights (75).
SELECT company_name, COUNT(DISTINCT employee_id) AS employee_count
FROM df_employee
WHERE month_year = (SELECT MAX(month_year) FROM df_employee)
GROUP BY company_name
ORDER BY employee_count DESC, company_name;

-- ============================================================
-- EXERCISE 4: Employees by city and over time
-- ============================================================

-- 4.1 Employees in each city in the latest month, with a percentage.
-- Result: Goiania 410 (63.86%), Brasilia 186 (28.97%), Palmas 46 (7.17%).
SELECT
    company_city,
    COUNT(DISTINCT employee_id) AS employee_count,
    ROUND(100.0 * COUNT(DISTINCT employee_id) / SUM(COUNT(DISTINCT employee_id)) OVER (), 2) AS percentage
FROM df_employee
WHERE month_year = (SELECT MAX(month_year) FROM df_employee)
GROUP BY company_city
ORDER BY employee_count DESC;

-- 4.2 Total employees each month.
-- Result: from 518 in 2022-01 to 642 in 2023-01 (13 months).
SELECT STRFTIME('%Y-%m', month_year) AS month, COUNT(DISTINCT employee_id) AS employee_count
FROM df_employee
GROUP BY month
ORDER BY month;

-- 4.3 Average number of employees per month.
-- Result: 599.
SELECT ROUND(AVG(employee_count), 2) AS avg_employees_per_month
FROM (
    SELECT month_year, COUNT(DISTINCT employee_id) AS employee_count
    FROM df_employee
    GROUP BY month_year
);

-- ============================================================
-- EXERCISE 5: Employment trends and salary metrics
-- ============================================================

-- 5.1 Lowest and highest monthly number of employees, with the month.
-- Result: minimum 518 in 2022-01, maximum 660 in 2022-11.
WITH monthly AS (
    SELECT STRFTIME('%Y-%m', month_year) AS month, COUNT(DISTINCT employee_id) AS employee_count
    FROM df_employee
    GROUP BY month
)
SELECT 'Minimum' AS measure, month, employee_count
FROM monthly WHERE employee_count = (SELECT MIN(employee_count) FROM monthly)
UNION ALL
SELECT 'Maximum', month, employee_count
FROM monthly WHERE employee_count = (SELECT MAX(employee_count) FROM monthly);

-- 5.2 Monthly average number of employees by function group.
-- Dividing by all months also counts months where a group had nobody.
-- Result: Professionals 253.08, Assistants 214.08, Administration 50.31,
-- Production Supervisors 28.69, Machine Operators 19.69, Engineering 14.85,
-- Trainees 12.15, Managers 6.15.
SELECT
    function_group,
    ROUND(1.0 * COUNT(*) / (SELECT COUNT(DISTINCT month_year) FROM df_employee), 2) AS avg_employees_per_month
FROM df_employee
GROUP BY function_group
ORDER BY avg_employees_per_month DESC;

-- 5.3 Average salary by year. 2023 only contains January.
-- Result: 1,664.33 in 2022 and 1,643.09 in 2023.
SELECT
    STRFTIME('%Y', month_year) AS year,
    COUNT(DISTINCT month_year) AS months_in_data,
    ROUND(AVG(salary), 2) AS average_salary
FROM df_employee
GROUP BY year
ORDER BY year;
