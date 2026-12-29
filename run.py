"""Build a synthetic (not real) sales database and run the SQL files."""
import re
import sqlite3
from pathlib import Path
import numpy as np
import pandas as pd

rng = np.random.default_rng(3)
con = sqlite3.connect(":memory:")
con.executescript(Path("01_schema.sql").read_text())

countries = ["DE", "AT", "NL", "PL"]
con.executemany("INSERT INTO customers VALUES (?,?)",
                [(i, str(rng.choice(countries, p=[0.55, 0.15, 0.15, 0.15]))) for i in range(1500)])
for i in range(120):
    price = round(float(rng.lognormal(3, 0.9)), 2)
    con.execute("INSERT INTO products VALUES (?,?,?,?)",
                (i, str(rng.choice(["Tools", "Electronics", "Office", "Safety"])),
                 price, round(price * float(rng.uniform(0.5, 0.85)), 2)))

popularity = rng.dirichlet(np.full(120, 0.4))
for order_id in range(12000):
    ordered = pd.Timestamp("2025-01-01") + pd.Timedelta(days=int(rng.integers(0, 365)))
    promised = ordered + pd.Timedelta(days=5)
    delivered = ordered + pd.Timedelta(days=int(rng.poisson(4)) + 1)
    con.execute("INSERT INTO orders VALUES (?,?,?,?,?)",
                (order_id, int(rng.integers(0, 1500)), str(ordered.date()), str(promised.date()),
                 None if rng.random() < 0.01 else str(delivered.date())))
    for product in rng.choice(120, int(rng.integers(1, 5)), replace=False, p=popularity):
        quantity = -1 if rng.random() < 0.005 else int(rng.integers(1, 8))
        con.execute("INSERT INTO order_items VALUES (?,?,?)", (order_id, int(product), quantity))

for file in ["02_quality_and_views.sql", "03_analysis.sql"]:
    for name, query in re.findall(r"-- name: (\w+)\n(.*?)(?=\n-- name:|\Z)", Path(file).read_text(), re.S):
        if name == "create_view":
            con.executescript(query)
            continue
        result = pd.read_sql(query.strip().rstrip(";"), con)
        result.to_csv(f"result_{name}.csv", index=False)
        print(f"\n## {name} ({len(result)} rows)\n{result.head(5).to_string(index=False)}")
