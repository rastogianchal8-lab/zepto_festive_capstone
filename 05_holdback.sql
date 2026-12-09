-- Result: average category gaps range from -3.37 percent to 2.12 percent.

-- Hold-back check: baseline from clean weeks 73 to 84 versus actual weeks 85 to 88
WITH baseline AS (
    SELECT sku_id, AVG(units_sold) AS base_avg
    FROM weekly_sales
    WHERE stockout_days = 0 AND week_no BETWEEN 73 AND 84
    GROUP BY sku_id
),
actual AS (
    SELECT sku_id, AVG(units_sold) AS actual_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 85 AND 88
    GROUP BY sku_id
),
gaps AS (
    SELECT s.category,
           (a.actual_avg - b.base_avg) * 100.0 / b.base_avg AS gap_pct
    FROM skus s
    JOIN baseline b ON s.sku_id = b.sku_id
    JOIN actual a ON s.sku_id = a.sku_id
)
SELECT category,
       COUNT(*) AS sku_count,
       ROUND(AVG(gap_pct), 2) AS avg_gap_pct
FROM gaps
GROUP BY category
ORDER BY category;