# Week 8, Day 1: Transforming and Ensuring Data Cleaning with SQL (Exercises XP)

- **Solution:** `employee_data_cleaning.sql` (SQLite)
- **Data:** `data/` holds the four source files: companies, employees, functions and salaries

## How to run

1. Open https://sqliteonline.com and import the four CSV files from `data/`.
2. For each file, set Column Name to "First Line" and the delimiter to `;`.
3. Check that the tables are called `companies`, `employees`, `functions` and `salaries`.
4. Run `employee_data_cleaning.sql` from the top.

All results below come from running the script on the full dataset.

## Exercises 1 and 2: Build and clean `df_employee`

| Step | Rows affected | Rows left |
|---|---|---|
| Join the four tables with `LEFT JOIN` | | 8,049 |
| Delete rows with a missing salary | 70 | 7,979 |
| Delete salaries of 1,000,000 (HR test entries) | 8 | 7,971 |
| Delete duplicates (same employee and month) | 184 | **7,787** |

Other fixes:

- **Dates:** the source uses `DD/MM/YYYY`, which SQLite's `DATE()` returns as NULL, so the text is rearranged first.
- **Salaries:** decimal commas are converted (`6335,56` becomes `6335.56`).
- **Labels:** corrected `Goianiaa`, `Commerciall`, `Construction Sites`, `Construction Site s` and `GOIAS`. Gender is written as Male or Female.

**Missing site categories:** the blanks all belong to four office companies, which are not construction sites. I labelled them "Not applicable" instead of deleting them, because deleting them would remove real employees from the counts.

## Exercise 3: Employees today, by company

"Today" is the latest month in the data, January 2023. There are **642 employees** in 20 companies.

| Company | Employees |
|---|---|
| The Crossings at Falcon Point | 107 |
| Regional Hospital | 82 |
| The Terraces at Diamond Heights | 75 |
| The Glades at Maplewood | 60 |
| The Greens at Fairway Hills | 57 |
| The Pines at Windward | 57 |
| The Meadows at Sunset Ridge | 39 |
| The Oasis at Desert Springs | 39 |
| The Sanctuary at Briarcliff | 37 |
| DM Company Head Quarters | 35 |
| DM Company Development Center | 24 |
| DM Company RH Center | 12 |
| The Landings at Ocean Breeze | 4 |
| The Grove at Parkside | 3 |
| The Villas at Hunter's Glen | 3 |
| The Arbors at Willow Creek | 2 |
| The Residences at Westlake | 2 |
| The Waters at Lake Austin | 2 |
| The Retreat at Oak Forest | 1 |
| The Summit at Laurel Canyon | 1 |

## Exercise 4: Employees by city and over time

January 2023:

| City | Employees | Share |
|---|---|---|
| Goiania | 410 | 63.86% |
| Brasilia | 186 | 28.97% |
| Palmas | 46 | 7.17% |

Employees each month:

| Month | Employees | Month | Employees |
|---|---|---|---|
| 2022-01 | 518 | 2022-08 | 620 |
| 2022-02 | 520 | 2022-09 | 633 |
| 2022-03 | 519 | 2022-10 | 592 |
| 2022-04 | 602 | 2022-11 | 660 |
| 2022-05 | 611 | 2022-12 | 643 |
| 2022-06 | 627 | 2023-01 | 642 |
| 2022-07 | 600 | | |

The average is **599 employees per month**.

## Exercise 5: Employment trends and salaries

- **Lowest month:** January 2022, with 518 employees
- **Highest month:** November 2022, with 660 employees

| Function group | Average employees per month |
|---|---|
| Professionals | 253.08 |
| Assistants | 214.08 |
| Administration | 50.31 |
| Production Supervisors | 28.69 |
| Machine Operators | 19.69 |
| Engineering | 14.85 |
| Trainees | 12.15 |
| Managers | 6.15 |

| Year | Months in data | Average salary |
|---|---|---|
| 2022 | 12 | 1,664.33 |
| 2023 | 1 (January only) | 1,643.09 |

The salary figures are averages of the monthly payments. The 2023 figure covers one month, so it is not a full-year average.
