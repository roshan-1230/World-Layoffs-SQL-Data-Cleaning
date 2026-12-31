# World-Layoffs-SQL-Data-Cleaning

# World Layoffs Data Cleaning (MySQL)

## Project overview

This is my first SQL data-cleaning project, completed as part of my Data Analyst learning journey. I used a World Layoffs dataset to practice preparing raw data for analysis.

The goal is to improve data quality by identifying duplicate records, standardizing inconsistent values, handling missing information, and validating the cleaned result.

## Tools used

- MySQL 8.0+
- SQL (CTEs, window functions, joins, aggregate functions, and data definition/manipulation statements)

## Dataset

The project expects a source table named `layoffs` inside a database named `world_layoffs`.

The SQL script does not include the dataset itself. Add/import your dataset into MySQL and make sure the table and column names match the script before running it.

Expected columns:

- `company`
- `location`
- `industry`
- `total_laid_off`
- `percentage_laid_off`
- `date`
- `stage`
- `country`
- `funds_raised_millions`

## Data-cleaning steps

### 1. Create staging tables

- Created `layoffs_staging` as a working copy of the original table.
- Kept the original `layoffs` table unchanged.
- Created a second staging table for duplicate removal.

### 2. Remove duplicate records

- Used `ROW_NUMBER()` with `PARTITION BY` across the dataset columns to identify exact duplicate rows.
- Reviewed rows with a row number greater than 1.
- Deleted the extra copies while keeping one record from each duplicate group.

### 3. Standardize values

- Used `TRIM()` to remove unwanted spaces from text fields.
- Converted blank industry values to `NULL`.
- Standardized industry values beginning with `Crypto` to `Crypto`.
- Standardized country values beginning with `United States` to `United States`.
- Converted date strings from `MM/DD/YYYY` to the MySQL `DATE` data type.

### 4. Handle missing values

- Used a self-join to fill missing industry values when another record for the same company had a known industry.
- Removed records where both `total_laid_off` and `percentage_laid_off` were `NULL`, because neither layoff measure was available.

### 5. Validate the cleaned data

- Checked the final row count.
- Reviewed the cleaned table.
- Checked remaining missing values in important columns.

## Files

| File | Description |
|---|---|
| `world_layoffs_data_cleaning.sql` | SQL script containing the cleaning workflow |
| `README.md` | Project documentation |

## How to run

1. Install and open MySQL 8.0 or later.
2. Create or select the `world_layoffs` database.
3. Import the World Layoffs dataset into a table named `layoffs`.
4. Confirm that the table has the expected columns listed above.
5. Open `world_layoffs_data_cleaning.sql` in MySQL Workbench.
6. Run the script from top to bottom.
7. Review the validation queries and inspect the final `layoffs_staging2` table.

## Important notes and assumptions

- The source table is not modified; the cleaning operations are performed on staging tables.
- Duplicate detection treats rows as duplicates when all listed dataset columns match.
- Missing industry values are filled based on another record with the same company name. This assumes the company has a consistent industry label.
- Records with both layoff measures missing are removed. This is a project decision and should be reconsidered if those records are needed for another analysis.
- The date conversion assumes source dates use the `MM/DD/YYYY` format. Inspect the conversion query before running the update if your source data uses another format.
- The script uses `DROP TABLE IF EXISTS` for its staging tables. If you have previous work in those staging tables that you need to keep, back it up before rerunning.

## Learning outcomes

Through this project, I practiced:

- Creating staging tables with `CREATE TABLE ... LIKE`
- Identifying duplicates with `ROW_NUMBER()` and window functions
- Cleaning text with `TRIM()`
- Standardizing values with `UPDATE`
- Converting text dates using `STR_TO_DATE()`
- Handling missing values using `NULL`, joins, and conditional logic
- Validating data after cleaning

## Author

Roshan Kumar Mandal

**Project type:** Beginner SQL Data Cleaning Project
