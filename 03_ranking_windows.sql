-- (a) Focus List: top 2 SKUs in each category by total units, weeks 37 to 40
WITH sku_totals AS (
    SELECT s.sku_id, s.sku_name, s.category,
           SUM(ws.units_sold) AS total_units
    FROM weekly_sales ws
    JOIN skus s ON ws.sku_id = s.sku_id
    WHERE ws.week_no BETWEEN 37 AND 40
    GROUP BY s.sku_id, s.sku_name, s.category
),
ranked AS (
    SELECT sku_id, sku_name, category, total_units,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY total_units DESC) AS rnk
    FROM sku_totals
)
SELECT sku_id, sku_name, category, total_units, rnk
FROM ranked
WHERE rnk <= 2
ORDER BY category, rnk;

-- (b) Running total: Sweets & Mithai network units per week, weeks 33 to 40
WITH weekly AS (
    SELECT ws.week_no, SUM(ws.units_sold) AS units
    FROM weekly_sales ws
    JOIN skus s ON ws.sku_id = s.sku_id
    WHERE s.category = 'Sweets & Mithai'
      AND ws.week_no BETWEEN 33 AND 40
    GROUP BY ws.week_no
)
SELECT week_no, units,
       SUM(units) OVER (ORDER BY week_no) AS running_units
FROM weekly
ORDER BY week_no;