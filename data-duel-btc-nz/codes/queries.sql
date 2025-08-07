#--1. Average BTC Market Cap by Year with Percentage Change --

SELECT 
    YEAR(date) AS year,
    ROUND(AVG(marketcap), 2) AS avg_marketcap,
    ROUND(AVG(close), 2) AS avg_btc_price,
    LAG(ROUND(AVG(marketcap), 2)) OVER (ORDER BY YEAR(date)) AS prev_avg_marketcap,
    ROUND(
        (ROUND(AVG(marketcap), 2) - LAG(ROUND(AVG(marketcap), 2)) OVER (ORDER BY YEAR(date))) 
        / LAG(ROUND(AVG(marketcap), 2)) OVER (ORDER BY YEAR(date)) * 100, 
        2
    ) AS marketcap_pct_change
FROM btc_prices
GROUP BY YEAR(date)
ORDER BY year;


#--2. NZ Sector Asset Growth Percentage by Year --
SELECT 
    LEFT(period, 4) AS year,
    ROUND(SUM(value), 2) AS total_assets,
    LAG(ROUND(SUM(value), 2)) OVER (ORDER BY LEFT(period, 4)) AS prev_total_assets,
    ROUND(
        (ROUND(SUM(value), 2) - LAG(ROUND(SUM(value), 2)) OVER (ORDER BY LEFT(period, 4)))
        / LAG(ROUND(SUM(value), 2)) OVER (ORDER BY LEFT(period, 4)) * 100,
        2
    ) AS asset_growth_pct
FROM balance_sheets
WHERE descriptor = 'Closing balance total assets'
  AND LEFT(period, 4) BETWEEN '2013' AND '2021'
GROUP BY LEFT(period, 4)
ORDER BY year;


#--3. Combined BTC and NZ Growth Data by Year --
WITH btc_growth AS (
    SELECT 
        YEAR(date) AS year,
        ROUND(AVG(marketcap), 2) AS BTC_avg_marketcap,
        LAG(ROUND(AVG(marketcap), 2)) OVER (ORDER BY YEAR(date)) AS prev_avg_marketcap,
        ROUND(
            (ROUND(AVG(marketcap), 2) - LAG(ROUND(AVG(marketcap), 2)) OVER (ORDER BY YEAR(date))) 
            / LAG(ROUND(AVG(marketcap), 2)) OVER (ORDER BY YEAR(date)) * 100, 
            2
        ) AS marketcap_pct_change
    FROM btc_prices
    GROUP BY YEAR(date)
),
nz_growth AS (
    SELECT 
        LEFT(period, 4) AS year,
        ROUND(SUM(value), 2) AS NZ_total_assets,
        LAG(ROUND(SUM(value), 2)) OVER (ORDER BY LEFT(period, 4)) AS prev_total_assets,
        ROUND(
            (ROUND(SUM(value), 2) - LAG(ROUND(SUM(value), 2)) OVER (ORDER BY LEFT(period, 4)))
            / LAG(ROUND(SUM(value), 2)) OVER (ORDER BY LEFT(period, 4)) * 100,
            2
        ) AS asset_growth_pct
    FROM balance_sheets
    WHERE descriptor = 'Closing balance total assets'
      AND LEFT(period, 4) BETWEEN '2013' AND '2021'
    GROUP BY LEFT(period, 4)
)
SELECT 
    b.year,
    b.BTC_avg_marketcap,
    b.marketcap_pct_change,
    n.NZ_total_assets,
    n.asset_growth_pct
FROM btc_growth b
JOIN nz_growth n ON b.year = n.year
ORDER BY b.year
LIMIT 100; 


#--3.2  BTC vs NZ Asset Growth Divergence by Year --
WITH btc_growth AS (
    SELECT 
        YEAR(date) AS year,
        ROUND(AVG(marketcap), 2) AS avg_marketcap,
        LAG(ROUND(AVG(marketcap), 2)) OVER (ORDER BY YEAR(date)) AS prev_avg_marketcap,
        ROUND(
            (ROUND(AVG(marketcap), 2) - LAG(ROUND(AVG(marketcap), 2)) OVER (ORDER BY YEAR(date))) 
            / LAG(ROUND(AVG(marketcap), 2)) OVER (ORDER BY YEAR(date)) * 100, 
            2
        ) AS marketcap_pct_change
    FROM btc_prices
    GROUP BY YEAR(date)
),
nz_growth AS (
    SELECT 
        LEFT(period, 4) AS year,
        ROUND(SUM(value), 2) AS total_assets,
        LAG(ROUND(SUM(value), 2)) OVER (ORDER BY LEFT(period, 4)) AS prev_total_assets,
        ROUND(
            (ROUND(SUM(value), 2) - LAG(ROUND(SUM(value), 2)) OVER (ORDER BY LEFT(period, 4)))
            / LAG(ROUND(SUM(value), 2)) OVER (ORDER BY LEFT(period, 4)) * 100,
            2
        ) AS asset_growth_pct
    FROM balance_sheets
    WHERE descriptor = 'Closing balance total assets'
      AND LEFT(period, 4) BETWEEN '2013' AND '2021'
    GROUP BY LEFT(period, 4)
)
SELECT 
    b.year,
    b.marketcap_pct_change,
    n.asset_growth_pct,
    ROUND(b.marketcap_pct_change - n.asset_growth_pct, 2) AS btc_vs_nz_divergence
FROM btc_growth b
JOIN nz_growth n ON b.year = n.year
ORDER BY b.year;


#--4.1  NZ Sector Asset Growth with Previous Year Comparison --

SELECT 
    LEFT(period, 4) AS year,
    ROUND(SUM(value), 2) AS total_assets,
    ROUND(SUM(value) - LAG(SUM(value)) OVER (ORDER BY LEFT(period, 4)), 2) AS asset_diff
FROM balance_sheets
WHERE descriptor = 'Closing balance total assets'
  AND LEFT(period, 4) BETWEEN '2013' AND '2021'
GROUP BY LEFT(period, 4)
ORDER BY year;

#--4.2 BTC Price growth with Previous Year Comparison
SELECT 
    YEAR(date) AS year,
    ROUND(AVG(close), 2) AS avg_btc_price,
    ROUND(AVG(close) - LAG(AVG(close)) OVER (ORDER BY YEAR(date)), 2) AS price_diff,
    ROUND(
        (AVG(close) - LAG(AVG(close)) OVER (ORDER BY YEAR(date))) 
        / LAG(AVG(close)) OVER (ORDER BY YEAR(date)) * 100,
        2
    ) AS price_pct_change
FROM btc_prices
WHERE YEAR(date) BETWEEN 2013 AND 2021
GROUP BY YEAR(date)
ORDER BY year;

#--4.3 BTC Market Cap growth with Previous Year Comparison
SELECT 
    YEAR(date) AS year,
    ROUND(AVG(marketcap), 2) AS avg_marketcap,
    ROUND(AVG(marketcap) - LAG(AVG(marketcap)) OVER (ORDER BY YEAR(date)), 2) AS marketcap_diff
FROM btc_prices
WHERE YEAR(date) BETWEEN 2013 AND 2021
GROUP BY YEAR(date)
ORDER BY year;


#--5. Top 3 Gainers and Losers by Sector Growth Percentage --
WITH sector_yearly AS (
    SELECT 
        inst_sector,
        LEFT(period, 4) AS year,
        ROUND(SUM(value), 2) AS total_assets,
        LAG(ROUND(SUM(value), 2)) OVER (PARTITION BY inst_sector ORDER BY LEFT(period, 4)) AS prev_year_assets
    FROM balance_sheets
    WHERE descriptor = 'Closing balance total assets'
      AND LEFT(period, 4) BETWEEN '2013' AND '2021'
    GROUP BY inst_sector, LEFT(period, 4)
),
sector_growth AS (
    SELECT
        inst_sector,
        year,
        total_assets,
        prev_year_assets,
        ROUND(
            CASE 
                WHEN prev_year_assets IS NULL THEN NULL
                ELSE (total_assets - prev_year_assets) / prev_year_assets * 100
            END, 2) AS pct_growth
    FROM sector_yearly
),
ranked_gainers AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY year ORDER BY pct_growth DESC) AS gain_rank
    FROM sector_growth
    WHERE pct_growth IS NOT NULL
),
ranked_losers AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY year ORDER BY pct_growth ASC) AS loss_rank
    FROM sector_growth
    WHERE pct_growth IS NOT NULL
)
SELECT 
    'Gainer' AS type,
    year,
    inst_sector,
    pct_growth
FROM ranked_gainers
WHERE gain_rank <= 3

UNION ALL

SELECT
    'Loser' AS type,
    year,
    inst_sector,
    pct_growth
FROM ranked_losers
WHERE loss_rank <= 3

ORDER BY year, type, pct_growth DESC
LIMIT 100;


#--6. Monthly BTC Price Growth Best and Worst Months --
WITH monthly_prices AS (
    SELECT
        YEAR(date) AS year,
        MONTH(date) AS month,
        ROUND(AVG(close), 2) AS avg_close_price
    FROM btc_prices
    WHERE YEAR(date) BETWEEN 2013 AND 2021
    GROUP BY YEAR(date), MONTH(date)
),
monthly_growth AS (
    SELECT
        year,
        month,
        avg_close_price,
        LAG(avg_close_price) OVER (PARTITION BY year ORDER BY month) AS prev_month_price,
        ROUND(
            CASE
                WHEN LAG(avg_close_price) OVER (PARTITION BY year ORDER BY month) IS NULL THEN NULL
                ELSE (avg_close_price - LAG(avg_close_price) OVER (PARTITION BY year ORDER BY month)) 
                     / LAG(avg_close_price) OVER (PARTITION BY year ORDER BY month) * 100
            END, 2
        ) AS pct_growth
    FROM monthly_prices
),
ranked_best AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY year ORDER BY pct_growth DESC) AS rank_best
    FROM monthly_growth
    WHERE pct_growth IS NOT NULL
),
ranked_worst AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY year ORDER BY pct_growth ASC) AS rank_worst
    FROM monthly_growth
    WHERE pct_growth IS NOT NULL
)
SELECT
    'Best' AS type,
    year,
    month,
    avg_close_price,
    pct_growth
FROM ranked_best
WHERE rank_best <= 3

UNION ALL

SELECT
    'Worst' AS type,
    year,
    month,
    avg_close_price,
    pct_growth
FROM ranked_worst
WHERE rank_worst <= 3

ORDER BY year, type, pct_growth DESC;



#--7. Monthly BTC Market Cap Growth Best and Worst Months --
SELECT
    YEAR(date) AS year,
    MONTH(date) AS month,
    ROUND(AVG(marketcap), 2) AS avg_monthly_marketcap,
    ROUND(AVG(close), 2) AS avg_btc_price
FROM btc_prices
WHERE YEAR(date) BETWEEN 2013 AND 2021
GROUP BY YEAR(date), MONTH(date)
ORDER BY year, month;


#--8. BTC Best and Worst Years  --
WITH yearly_prices AS (
    SELECT
        YEAR(date) AS year,
        ROUND(AVG(close), 2) AS avg_btc_price
    FROM btc_prices
    WHERE YEAR(date) BETWEEN 2013 AND 2021
    GROUP BY YEAR(date)
),
yearly_growth AS (
    SELECT
        year,
        avg_btc_price,
        LAG(avg_btc_price) OVER (ORDER BY year) AS prev_year_price,
        ROUND(
            CASE
                WHEN LAG(avg_btc_price) OVER (ORDER BY year) IS NULL THEN NULL
                ELSE (avg_btc_price - LAG(avg_btc_price) OVER (ORDER BY year)) 
                     / LAG(avg_btc_price) OVER (ORDER BY year) * 100
            END, 2
        ) AS pct_growth
    FROM yearly_prices
),
ranked_best AS (
    SELECT
        *,
        ROW_NUMBER() OVER (ORDER BY pct_growth DESC) AS best_rank
    FROM yearly_growth
    WHERE pct_growth IS NOT NULL
),
ranked_worst AS (
    SELECT
        *,
        ROW_NUMBER() OVER (ORDER BY pct_growth ASC) AS worst_rank
    FROM yearly_growth
    WHERE pct_growth IS NOT NULL
)
SELECT
    'Best' AS type,
    year,
    avg_btc_price,
    pct_growth
FROM ranked_best
WHERE best_rank <= 3

UNION ALL

SELECT
    'Worst' AS type,
    year,
    avg_btc_price,
    pct_growth
FROM ranked_worst
WHERE worst_rank <= 3

ORDER BY type, pct_growth DESC;


#--9. NZ Sector Asset Growth Best and Worst Years --
WITH yearly_assets AS (
    SELECT
        LEFT(period, 4) AS year,
        ROUND(SUM(value), 2) AS total_assets
    FROM balance_sheets
    WHERE descriptor = 'Closing balance total assets'
      AND LEFT(period, 4) BETWEEN '2013' AND '2021'
    GROUP BY LEFT(period, 4)
),
yearly_growth AS (
    SELECT
        year,
        total_assets,
        LAG(total_assets) OVER (ORDER BY year) AS prev_year_assets,
        ROUND(
            CASE
                WHEN LAG(total_assets) OVER (ORDER BY year) IS NULL THEN NULL
                ELSE (total_assets - LAG(total_assets) OVER (ORDER BY year))
                     / LAG(total_assets) OVER (ORDER BY year) * 100
            END, 2
        ) AS pct_growth
    FROM yearly_assets
),
ranked_best AS (
    SELECT
        *,
        ROW_NUMBER() OVER (ORDER BY pct_growth DESC) AS best_rank
    FROM yearly_growth
    WHERE pct_growth IS NOT NULL
),
ranked_worst AS (
    SELECT
        *,
        ROW_NUMBER() OVER (ORDER BY pct_growth ASC) AS worst_rank
    FROM yearly_growth
    WHERE pct_growth IS NOT NULL
)
SELECT
    'Best' AS type,
    year,
    total_assets,
    pct_growth
FROM ranked_best
WHERE best_rank <= 3

UNION ALL

SELECT
    'Worst' AS type,
    year,
    total_assets,
    pct_growth
FROM ranked_worst
WHERE worst_rank <= 3

ORDER BY type, pct_growth DESC;
