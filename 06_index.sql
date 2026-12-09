-- Plan before the index: SCAN weekly_sales (reads every row)
-- Plan after the index: SEARCH weekly_sales USING INDEX idx_ws_sku (sku_id=?)
-- Why sku_id suits an index: many queries look up one SKU at a time, so the index lets the database jump to that SKU's rows instead of reading all 1760.

-- Plan BEFORE the index
EXPLAIN QUERY PLAN SELECT * FROM weekly_sales WHERE sku_id = 13;

CREATE INDEX idx_ws_sku ON weekly_sales(sku_id);

-- Plan AFTER the index
EXPLAIN QUERY PLAN SELECT * FROM weekly_sales WHERE sku_id = 13;