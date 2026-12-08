-- Results of verify.sql:
-- skus = 21
-- calendar_weeks = 92
-- weekly_sales_rows = 1760
-- committed_orders = 20
-- season counts: Festive = 8, Regular = 84
SELECT COUNT(*) AS skus FROM skus;
SELECT COUNT(*) AS calendar_weeks FROM calendar_weeks;
SELECT COUNT(*) AS weekly_sales_rows FROM weekly_sales;
SELECT COUNT(*) AS committed_orders FROM committed_orders;
SELECT season, COUNT(*) AS weeks FROM calendar_weeks GROUP BY season;