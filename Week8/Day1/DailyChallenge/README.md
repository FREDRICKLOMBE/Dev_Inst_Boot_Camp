# Week 8, Day 1 Daily Challenge: Cleaning Employee Record Data with SQL

**Solution:** `employee_records_cleaning.sql` (SQLite). It creates its own data, so nothing needs importing.

Run it in a new, empty database, because it replaces any existing table called `employees`. The raw table is kept unchanged and all fixes are made in `employees_clean`.

| Task | What I found | What I did |
|---|---|---|
| Missing values | 1 missing department (id 13, Dave Smith) | Labelled it "Unknown" and kept the row |
| Duplicates | No full duplicates. Jane Hill appears twice (ids 5 and 19) with a different salary, hire date and department | Kept both as separate people |
| Structural issues | 1 name in lower case (id 3, `joe smith`) | Changed it to `Joe Smith` and trimmed all text |
| Data types | `hire_date` was plain text; all 20 dates are valid | Stored as `DATE`, with a rule that rejects invalid dates |
| Outliers | None. Salaries run from 55,000.25 to 95,000.25, inside the IQR limits of 39,875.66 to 110,875.41 | Removed nothing |
| Normalization | Salaries needed a common scale | Added `salary_scaled` from 0 (lowest) to 1 (highest) in the `employees_analysis` view |

**Final dataset:** 20 employees. Two rows changed: ids 3 and 13.
