-- ============================================================================
-- 1. DATA TYPE PREPARATION
--    Convert total_laid_off to INT so it can be used in numeric aggregations.
-- ============================================================================

ALTER TABLE `layoffs_staging2`
    MODIFY COLUMN `total_laid_off` INT;


-- ============================================================================
-- 2. MAXIMUM LAYOFFS IN A SINGLE RECORD
-- ============================================================================

SELECT
    MAX(`total_laid_off`) AS `max_layoffs_in_record`
FROM `layoffs_staging2`;


-- ============================================================================
-- 3. TOTAL LAYOFFS BY INDUSTRY
-- ============================================================================

SELECT
    `industry`,
    SUM(`total_laid_off`) AS `total_layoffs`
FROM `layoffs_staging2`
GROUP BY `industry`
ORDER BY `total_layoffs` DESC;


-- ============================================================================
-- 4. TOTAL LAYOFFS BY COUNTRY
-- ============================================================================

SELECT
    `country`,
    SUM(`total_laid_off`) AS `total_layoffs`
FROM `layoffs_staging2`
GROUP BY `country`
ORDER BY `total_layoffs` DESC;


-- ============================================================================
-- 5. TOTAL LAYOFFS BY YEAR
-- ============================================================================

SELECT
    YEAR(`date`) AS `layoff_year`,
    SUM(`total_laid_off`) AS `total_layoffs`
FROM `layoffs_staging2`
GROUP BY YEAR(`date`)
ORDER BY `layoff_year` DESC;


-- ============================================================================
-- 6. TOTAL LAYOFFS BY MONTH
--    DATE_FORMAT is used to group dates in YYYY-MM format.
-- ============================================================================

SELECT
    DATE_FORMAT(`date`, '%Y-%m') AS `layoff_month`,
    SUM(`total_laid_off`) AS `total_layoffs`
FROM `layoffs_staging2`
WHERE `date` IS NOT NULL
GROUP BY DATE_FORMAT(`date`, '%Y-%m')
ORDER BY `layoff_month` ASC;


-- ============================================================================
-- 7. MONTHLY ROLLING TOTAL
--    Calculate the cumulative layoffs month by month.
-- ============================================================================

WITH `monthly_layoffs` AS (
    SELECT
        DATE_FORMAT(`date`, '%Y-%m') AS `layoff_month`,
        SUM(`total_laid_off`) AS `monthly_total`
    FROM `layoffs_staging2`
    WHERE `date` IS NOT NULL
    GROUP BY DATE_FORMAT(`date`, '%Y-%m')
)
SELECT
    `layoff_month`,
    `monthly_total`,
    SUM(`monthly_total`) OVER (
        ORDER BY `layoff_month`
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS `rolling_total`
FROM `monthly_layoffs`
ORDER BY `layoff_month` ASC;


-- ============================================================================
-- 8. TOP 5 COMPANIES WITH THE MOST LAYOFFS PER YEAR
--    DENSE_RANK assigns the same rank to tied values. Therefore, more than
--    five companies may appear for a year when there are ties.
-- ============================================================================

WITH `company_yearly_layoffs` AS (
    SELECT
        `company`,
        YEAR(`date`) AS `layoff_year`,
        SUM(`total_laid_off`) AS `total_layoffs`
    FROM `layoffs_staging2`
    GROUP BY
        `company`,
        YEAR(`date`)
),
`ranked_company_layoffs` AS (
    SELECT
        `company`,
        `layoff_year`,
        `total_layoffs`,
        DENSE_RANK() OVER (
            PARTITION BY `layoff_year`
            ORDER BY `total_layoffs` DESC
        ) AS `layoff_rank`
    FROM `company_yearly_layoffs`
    WHERE `layoff_year` IS NOT NULL
)
SELECT
    `company`,
    `layoff_year`,
    `total_layoffs`,
    `layoff_rank`
FROM `ranked_company_layoffs`
WHERE `layoff_rank` <= 5
ORDER BY
    `layoff_year` DESC,
    `layoff_rank` ASC,
    `company` ASC;


-- ============================================================================
-- END OF EXPLORATORY DATA ANALYSIS
-- ============================================================================
