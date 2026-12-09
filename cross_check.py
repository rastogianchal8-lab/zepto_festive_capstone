import sqlite3

def fetch_rows(sql):
    conn = sqlite3.connect("zepto_festive.db")
    conn.row_factory = sqlite3.Row
    rows = [dict(r) for r in conn.execute(sql).fetchall()]
    conn.close()
    return rows

# ---- write your code below this line ----
rows = fetch_rows("""
SELECT w.week_no, w.sku_id, s.category, w.units_sold, w.stockout_days, c.season
FROM weekly_sales w
JOIN skus s ON w.sku_id = s.sku_id
JOIN calendar_weeks c ON w.week_no = c.week_no
""")


def clean_values(rows, sku_id, first_week, last_week):
    values = []
    for r in rows:
        if r["sku_id"] == sku_id and r["stockout_days"] == 0 and first_week <= r["week_no"] <= last_week:
            values.append(r["units_sold"])
    return values


def mean_of(values):
    return sum(values) / len(values)

failures = 0
lines = []

# distinct SKU ids and SKU -> category dictionary
sku_ids = []
category_of = {}
for r in rows:
    if r["sku_id"] not in category_of:
        category_of[r["sku_id"]] = r["category"]
        sku_ids.append(r["sku_id"])
sku_ids.sort()

# baseline check, weeks 77 to 88
sql_rows = fetch_rows("""
SELECT sku_id, ROUND(AVG(units_sold), 2) AS b FROM weekly_sales
WHERE week_no BETWEEN 77 AND 88 AND stockout_days = 0 GROUP BY sku_id
""")
sql_baseline = {}
for r in sql_rows:
    sql_baseline[r["sku_id"]] = r["b"]

for sku in sku_ids:
    vals = clean_values(rows, sku, 77, 88)
    py_base = round(mean_of(vals), 2)
    sql_b = sql_baseline[sku]
    if py_base == sql_b:
        status = "OK"
    else:
        status = "MISMATCH"
        failures += 1
    lines.append(f"SKU {sku} | clean weeks {len(vals)} | baseline {py_base} | SQL {sql_b} | {status}")

    # stock-out incidence by season, from your 02_aggregation_joins.sql (c) result
sql_incidence = {"Festive": 22.5, "Regular": 6.01}
total_by_season = {}
hit_by_season = {}
for r in rows:
    s = r["season"]
    total_by_season[s] = total_by_season.get(s, 0) + 1
    if r["stockout_days"] > 0:
        hit_by_season[s] = hit_by_season.get(s, 0) + 1

for season in sorted(total_by_season):
    pct = round(hit_by_season.get(season, 0) * 100.0 / total_by_season[season], 2)
    if pct != sql_incidence[season]:
        failures += 1
    lines.append(f"{season} | stock-out incidence {pct}%")

    # category uplift
uplifts = {}
for sku in sku_ids:
    pre = clean_values(rows, sku, 25, 36)
    fest = clean_values(rows, sku, 37, 40)
    if len(pre) > 0 and len(fest) > 0:
        u = mean_of(fest) / mean_of(pre)
        cat = category_of[sku]
        if cat not in uplifts:
            uplifts[cat] = []
        uplifts[cat].append(u)

sql_up_rows = fetch_rows("""
WITH bp AS (SELECT sku_id, AVG(units_sold) AS a FROM weekly_sales WHERE week_no BETWEEN 25 AND 36 AND stockout_days = 0 GROUP BY sku_id),
fp AS (SELECT sku_id, AVG(units_sold) AS a FROM weekly_sales WHERE week_no BETWEEN 37 AND 40 AND stockout_days = 0 GROUP BY sku_id)
SELECT s.category, AVG(fp.a / bp.a) AS u FROM skus s JOIN bp ON s.sku_id = bp.sku_id JOIN fp ON s.sku_id = fp.sku_id GROUP BY s.category
""")
sql_uplift = {}
for r in sql_up_rows:
    sql_uplift[r["category"]] = r["u"]

for cat in sorted(uplifts):
    py_u = mean_of(uplifts[cat])
    sql_u = sql_uplift[cat]
    if abs(py_u - sql_u) < 0.0001:
        status = "OK"
    else:
        status = "MISMATCH"
        failures += 1
    lines.append(f"{cat} | uplift {round(py_u, 4)} | SQL {round(sql_u, 4)} | {status}")

# final line and print
if failures == 0:
    lines.append("ALL CHECKS PASSED")
else:
    lines.append(f"CHECKS FAILED: {failures}")

print("\n".join(lines))