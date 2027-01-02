# World Layoffs SQL Data Cleaning & Exploratory Data Analysis

## Project Overview

This project focuses on cleaning and analyzing a World Layoffs dataset using MySQL. It is part of my Data Analyst learning journey, where I apply SQL concepts to real-world data.

The project is divided into two major phases:

1. **Data Cleaning:** Preparing raw data by removing duplicates, standardizing inconsistent values, handling missing information, and validating the cleaned dataset.
2. **Exploratory Data Analysis (EDA):** Analyzing global layoffs to identify trends, patterns, and insights across companies, industries, countries, and years.

The objective is to transform raw data into a structured and reliable dataset that can be used for meaningful analysis.

## Tools & Technologies

- MySQL 8.0+
- MySQL Workbench
- SQL

**SQL concepts used:**
- Common Table Expressions (CTEs)
- Window Functions (`ROW_NUMBER`, `DENSE_RANK`)
- Aggregate Functions (`SUM`, `MAX`)
- Joins and Self-Joins
- Subqueries
- Date Functions
- Data Definition Language (DDL)
- Data Manipulation Language (DML)

## Dataset

The project uses a World Layoffs dataset containing information about company layoffs across different countries and industries.

**Expected columns:**

- `company`
- `location`
- `industry`
- `total_laid_off`
- `percentage_laid_off`
- `date`
- `stage`
- `country`
- `funds_raised_millions`

The original dataset is imported into a MySQL table named `layoffs` inside the `world_layoffs` database.

## Project Workflow

### Phase 1: Data Cleaning

The objective of this phase is to improve data quality and prepare the dataset for analysis.

**1. Creating Staging Tables**
- Created staging tables as working copies of the original dataset.
- Preserved the original table to avoid modifying raw data.

**2. Removing Duplicate Records**
- Used `ROW_NUMBER()` with `PARTITION BY` to identify duplicate records.
- Reviewed duplicate rows.
- Removed extra copies while retaining one record from each duplicate group.

**3. Standardizing Data**
- Used `TRIM()` to remove unwanted spaces.
- Converted blank industry values into `NULL`.
- Standardized industry values beginning with `Crypto`.
- Standardized country values beginning with `United States`.
- Converted date strings into the MySQL `DATE` data type.

**4. Handling Missing Values**
- Used self-joins to populate missing industry values based on matching company records.
- Removed records where both `total_laid_off` and `percentage_laid_off` were `NULL`.

**5. Data Validation**
- Checked the final row count.
- Reviewed the cleaned dataset.
- Checked remaining missing values in important columns.

**Final Output:** `layoffs_staging2`

### Phase 2: Exploratory Data Analysis (EDA)

After cleaning the dataset, performed exploratory analysis to identify important patterns and trends in global layoffs.

**1. Maximum Layoffs**
- Identified the highest number of layoffs recorded in a single record.

**2. Layoffs by Industry**
- Analyzed total layoffs across different industries.
- Identified industries with the highest number of layoffs.

**3. Layoffs by Country**
- Compared total layoffs across countries.
- Identified countries most affected by layoffs.

**4. Yearly Layoff Trends**
- Analyzed layoffs by year.
- Examined how layoffs changed over time.

**5. Monthly Layoff Trends**
- Aggregated layoffs by month.
- Identified monthly patterns in layoffs.

**6. Rolling Total of Layoffs**
- Used CTEs and window functions to calculate cumulative layoffs over time.
- Analyzed the progression of layoffs month by month.

**7. Top 5 Companies by Layoffs Each Year**
- Aggregated layoffs by company and year.
- Used `DENSE_RANK()` to rank companies within each year.
- Identified the top five ranked companies for each year, including ties.

## Repository Structure

```text
World-Layoffs-SQL-Data-Cleaning/
│
├── Data/
│   └── layoffs.csv
│
├── SQL/
│   ├── world_layoffs_data_cleaning.sql
│   └── layoffs_exploratory_data_analysis.sql
│
└── README.md
```

## How to Run the Project

1. Install MySQL 8.0 or later.
2. Open MySQL Workbench.
3. Create a database named `world_layoffs`.
4. Import the World Layoffs dataset into a table named `layoffs`.
5. Verify that the dataset columns match the expected column names.
6. Run `world_layoffs_data_cleaning.sql` from top to bottom.
7. Verify the cleaned data in `layoffs_staging2`.
8. Run `layoffs_exploratory_data_analysis.sql`.
9. Review the analytical query results.

## Important Notes

- The original dataset is preserved during the cleaning process.
- The EDA script uses the cleaned table `layoffs_staging2`.
- The EDA script modifies `total_laid_off` to the `INT` data type.
- Duplicate detection is based on matching values across all dataset columns.
- Missing industry values are populated using matching company records.
- Records with both layoff measures missing are removed as part of the cleaning process.
- The SQL scripts should be executed in the correct order: Data Cleaning first, followed by EDA.
- Back up existing staging tables before rerunning the cleaning script because it recreates them.

## Key Learning Outcomes

Through this project, I gained practical experience in:

- Cleaning and transforming raw datasets using SQL.
- Identifying and removing duplicate records.
- Handling missing and inconsistent data.
- Working with CTEs and window functions.
- Performing data aggregation and grouping.
- Analyzing yearly and monthly trends.
- Calculating rolling totals.
- Ranking companies using `DENSE_RANK()`.
- Writing structured and reusable SQL queries.

## Author

**Roshan Kumar Mandal**

**Project Type:** SQL Data Cleaning & Exploratory Data Analysis

**Focus:** Data Analytics | MySQL | SQL

---

*This project represents my hands-on learning experience in SQL and my journey toward becoming a Data Analyst.*
