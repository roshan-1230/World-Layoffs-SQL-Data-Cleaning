/*
===============================================================================
PROJECT: World Layoffs Data Cleaning
DATABASE: MySQL 8.0+
PURPOSE: Clean and standardize the World Layoffs dataset before analysis.

IMPORTANT:
- This script keeps the original `layoffs` table unchanged.
- It creates working tables named `layoffs_staging` and `layoffs_staging2`.
- Review the validation queries before using the cleaned table for analysis.
- Run this script on a practice copy of your database first.
===============================================================================
*/

-- ---------------------------------------------------------------------------
-- 0. Create a working copy
-- ---------------------------------------------------------------------------

USE world_layoffs;

SELECT *
FROM layoffs;

-- Create a staging table with the same columns and data types as the source.
DROP TABLE IF EXISTS layoffs_staging;
CREATE TABLE layoffs_staging LIKE layoffs;

INSERT INTO layoffs_staging
SELECT *
FROM layoffs;

-- Confirm that the copy was created.
SELECT COUNT(*) AS source_rows FROM layoffs;
SELECT COUNT(*) AS staging_rows FROM layoffs_staging;


-- ---------------------------------------------------------------------------
-- 1. Identify and remove duplicate records
-- ---------------------------------------------------------------------------

/*
ROW_NUMBER() assigns a number to records that have identical values across
the listed columns. The first record gets row_num = 1; additional copies
get row_num > 1.

The partition columns represent all fields in this dataset.
*/

WITH duplicate_cte AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY
                   company,
                   location,
                   industry,
                   total_laid_off,
                   percentage_laid_off,
                   `date`,
                   stage,
                   country,
                   funds_raised_millions
               ORDER BY company
           ) AS row_num
    FROM layoffs_staging
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1;

-- Create a second staging table, preserving the original column data types.
DROP TABLE IF EXISTS layoffs_staging2;
CREATE TABLE layoffs_staging2 LIKE layoffs_staging;

ALTER TABLE layoffs_staging2
ADD COLUMN row_num INT;

INSERT INTO layoffs_staging2 (
    company,
    location,
    industry,
    total_laid_off,
    percentage_laid_off,
    `date`,
    stage,
    country,
    funds_raised_millions,
    row_num
)
SELECT
    company,
    location,
    industry,
    total_laid_off,
    percentage_laid_off,
    `date`,
    stage,
    country,
    funds_raised_millions,
    ROW_NUMBER() OVER (
        PARTITION BY
            company,
            location,
            industry,
            total_laid_off,
            percentage_laid_off,
            `date`,
            stage,
            country,
            funds_raised_millions
        ORDER BY company
    ) AS row_num
FROM layoffs_staging;

-- Inspect duplicates before deleting them.
SELECT *
FROM layoffs_staging2
WHERE row_num > 1;

-- Keep one copy of each exact duplicate record.
DELETE FROM layoffs_staging2
WHERE row_num > 1;

-- Check that no duplicate groups remain.
WITH duplicate_check AS (
    SELECT
        company,
        location,
        industry,
        total_laid_off,
        percentage_laid_off,
        `date`,
        stage,
        country,
        funds_raised_millions,
        COUNT(*) AS record_count
    FROM layoffs_staging2
    GROUP BY
        company,
        location,
        industry,
        total_laid_off,
        percentage_laid_off,
        `date`,
        stage,
        country,
        funds_raised_millions
    HAVING COUNT(*) > 1
)
SELECT *
FROM duplicate_check;


-- ---------------------------------------------------------------------------
-- 2. Standardize inconsistent values
-- ---------------------------------------------------------------------------

-- Remove leading and trailing spaces from company names.
UPDATE layoffs_staging2
SET company = TRIM(company);

-- Convert blank industry values into NULL so they can be handled consistently.
UPDATE layoffs_staging2
SET industry = NULLIF(TRIM(industry), '');

-- Group industry labels that begin with "Crypto" under one standard value.
UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

-- Remove extra spaces from text columns.
UPDATE layoffs_staging2
SET
    location = TRIM(location),
    stage = TRIM(stage),
    country = TRIM(country);

-- Standardize United States country labels, including values with a suffix.
UPDATE layoffs_staging2
SET country = 'United States'
WHERE country LIKE 'United States%';

-- Inspect date values and their converted format before updating.
SELECT
    `date` AS original_date,
    STR_TO_DATE(`date`, '%m/%d/%Y') AS converted_date
FROM layoffs_staging2;

-- Convert text dates from MM/DD/YYYY into MySQL DATE values.
UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;


-- ---------------------------------------------------------------------------
-- 3. Handle missing and NULL values
-- ---------------------------------------------------------------------------

-- Inspect records for Airbnb as an example of missing industry information.
SELECT *
FROM layoffs_staging2
WHERE company = 'Airbnb';

-- Find records where industry is missing.
SELECT *
FROM layoffs_staging2
WHERE industry IS NULL;

-- Fill missing industry values when another record for the same company
-- has a known industry. This assumes a company uses the same industry label.
UPDATE layoffs_staging2 AS t1
JOIN layoffs_staging2 AS t2
    ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
  AND t2.industry IS NOT NULL;

-- Review any industry values that are still missing.
SELECT *
FROM layoffs_staging2
WHERE industry IS NULL;

-- Inspect records where both layoff measures are unavailable.
SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL
  AND percentage_laid_off IS NULL;

-- Remove these records because neither the number nor the percentage
-- of employees laid off is available for analysis.
DELETE FROM layoffs_staging2
WHERE total_laid_off IS NULL
  AND percentage_laid_off IS NULL;


-- ---------------------------------------------------------------------------
-- 4. Final cleanup and validation
-- ---------------------------------------------------------------------------

-- Remove the helper column used for duplicate detection.
ALTER TABLE layoffs_staging2
DROP COLUMN row_num;

-- Check the final number of records.
SELECT COUNT(*) AS cleaned_rows
FROM layoffs_staging2;

-- Review the cleaned dataset.
SELECT *
FROM layoffs_staging2
ORDER BY `date`, company;

-- Check remaining NULL values in important columns.
SELECT
    SUM(company IS NULL OR company = '') AS missing_company,
    SUM(industry IS NULL OR industry = '') AS missing_industry,
    SUM(`date` IS NULL) AS missing_date,
    SUM(total_laid_off IS NULL) AS missing_total_laid_off,
    SUM(percentage_laid_off IS NULL) AS missing_percentage_laid_off
FROM layoffs_staging2;

/*
FINAL OUTPUT:
The cleaned data is stored in `layoffs_staging2`.

The original `layoffs` table remains unchanged and can be used for comparison.
*/
