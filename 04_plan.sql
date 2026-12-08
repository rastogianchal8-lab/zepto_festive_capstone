-- (a) Plan table: one row per SKU that has sales
WITH pre_festive AS (
    SELECT sku_id, AVG(units_sold) AS pre_avg
    FROM weekly_sales
    WHERE stockout_days = 0 AND week_no BETWEEN 25 AND 36
    GROUP BY sku_id
),
festive AS (
    SELECT sku_id, AVG(units_sold) AS fest_avg
    FROM weekly_sales
    WHERE stockout_days = 0 AND week_no BETWEEN 37 AND 40
    GROUP BY sku_id
),
sku_uplift AS (
    SELECT s.sku_id, s.category, f.fest_avg / p.pre_avg AS uplift
    FROM skus s
    JOIN pre_festive p ON s.sku_id = p.sku_id
    JOIN festive f ON s.sku_id = f.sku_id
),
category_uplift AS (
    SELECT category, AVG(uplift) AS cat_uplift
    FROM sku_uplift
    GROUP BY category
),
current_baseline AS (
    SELECT sku_id, COUNT(*) AS clean_weeks, AVG(units_sold) AS baseline
    FROM weekly_sales
    WHERE stockout_days = 0 AND week_no BETWEEN 77 AND 88
    GROUP BY sku_id
)
SELECT s.sku_id, s.sku_name, s.category,
       cb.clean_weeks,
       ROUND(cb.baseline, 2) AS baseline_units,
       ROUND(cu.cat_uplift, 4) AS category_uplift,
       ROUND(cb.baseline * cu.cat_uplift, 0) AS planned_weekly_units,
       co.committed_weekly_units
FROM skus s
JOIN current_baseline cb ON s.sku_id = cb.sku_id
JOIN category_uplift cu ON s.category = cu.category
JOIN committed_orders co ON s.sku_id = co.sku_id
ORDER BY s.sku_id;

-- (b) focus_weeks: clean rows of the 8 Focus-List SKUs for weeks 77 to 88
WITH sku_totals AS (
    SELECT s.sku_id, s.category, SUM(ws.units_sold) AS total_units
    FROM weekly_sales ws
    JOIN skus s ON ws.sku_id = s.sku_id
    WHERE ws.week_no BETWEEN 37 AND 40
    GROUP BY s.sku_id, s.category
),
ranked AS (
    SELECT sku_id,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY total_units DESC) AS rnk
    FROM sku_totals
),
focus AS (
    SELECT sku_id FROM ranked WHERE rnk <= 2
)
SELECT ws.week_no, ws.sku_id, s.sku_name, s.category, ws.units_sold
FROM weekly_sales ws
JOIN skus s ON ws.sku_id = s.sku_id
WHERE ws.sku_id IN (SELECT sku_id FROM focus)
  AND ws.stockout_days = 0
  AND ws.week_no BETWEEN 77 AND 88
ORDER BY ws.sku_id, ws.week_no;

-- (c) category uplift using every row, with no stockout_days filter anywhere
WITH pre_festive AS (
    SELECT sku_id, AVG(units_sold) AS pre_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
    GROUP BY sku_id
),
festive AS (
    SELECT sku_id, AVG(units_sold) AS fest_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
    GROUP BY sku_id
),
sku_uplift AS (
    SELECT s.category, f.fest_avg / p.pre_avg AS uplift
    FROM skus s
    JOIN pre_festive p ON s.sku_id = p.sku_id
    JOIN festive f ON s.sku_id = f.sku_id
)
SELECT category, ROUND(AVG(uplift), 4) AS category_uplift_all_weeks
FROM sku_uplift
GROUP BY category
ORDER BY category;

-- Comparison: the all-weeks uplifts (2.0073, 2.8552, 1.3723, 2.2939) are lower
-- than the clean-week uplifts (2.0771, 3.0651, 1.427, 2.4028) in every category.
-- Stock-out weeks record fewer units than customers wanted, and these are most
-- common in the festive weeks, so counting them pulls the festive average down.