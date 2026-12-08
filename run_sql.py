import sqlite3, sys

conn = sqlite3.connect("zepto_festive.db")
sql = open(sys.argv[1], encoding="utf-8").read()

for stmt in sql.split(";"):
    if stmt.strip() == "":
        continue
    cur = conn.execute(stmt)
    if cur.description:
        print([c[0] for c in cur.description])
        for row in cur.fetchall():
            print(row)
        print()

conn.commit()