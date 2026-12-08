import sqlite3, sys, csv

sql_file = sys.argv[1]
query_number = int(sys.argv[2])
out_file = sys.argv[3]

conn = sqlite3.connect("zepto_festive.db")
statements = [s for s in open(sql_file, encoding="utf-8").read().split(";") if s.strip() != ""]
cur = conn.execute(statements[query_number - 1])
header = [c[0] for c in cur.description]
rows = cur.fetchall()

with open(out_file, "w", newline="", encoding="utf-8") as f:
    writer = csv.writer(f)
    writer.writerow(header)
    writer.writerows(rows)

print(len(rows), "rows written to", out_file)