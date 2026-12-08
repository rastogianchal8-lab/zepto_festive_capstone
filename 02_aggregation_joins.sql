-- (a) INNER JOIN, GROUP BY category, HAVING total units above 300000
SELECT s.category,
       SUM(ws.units_sold) AS total_units,
       SUM(ws.stockout_days) AS total_stockout_days
FROM weekly_sales ws
INNER JOIN skus s ON ws.sku_id = s.sku_id
GROUP BY s.category
HAVING SUM(ws.units_sold) > 300000
ORDER BY total_units DESC;

-- (b) LEFT JOIN, count weeks per SKU, fewest first
SELECT s.sku_id, s.sku_name,
       COUNT(ws.week_no) AS sku_weeks
FROM skus s
LEFT JOIN weekly_sales ws ON s.sku_id = ws.sku_id
GROUP BY s.sku_id, s.sku_name
ORDER BY sku_weeks ASC;

-- (c) Stock-out incidence by season using two CTEs and a JOIN
WITH sku_weeks_tbl AS (
    SELECT ws.week_no, ws.stockout_days, cw.season
    FROM weekly_sales ws
    JOIN calendar_weeks cw ON ws.week_no = cw.week_no
),
season_counts AS (
    SELECT season,
           COUNT(*) AS total_sku_weeks,
           SUM(CASE WHEN stockout_days > 0 THEN 1 ELSE 0 END) AS affected_sku_weeks
    FROM sku_weeks_tbl
    GROUP BY season
)
SELECT season,
       total_sku_weeks,
       affected_sku_weeks,
       ROUND(affected_sku_weeks * 100.0 / total_sku_weeks, 2) AS incidence_pct
FROM season_counts;