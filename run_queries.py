"""Run every named query in sql/*.sql against the Chinook database.

Usage:
    python run_queries.py              # run all queries and print the results
    python run_queries.py top_artists  # run one query by name

Each query in the .sql files starts with a line `-- name: <query_name>`.
"""
import re
import sqlite3
import sys
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parent
DB_PATH = ROOT / "data" / "chinook.sqlite"


def load_queries(sql_dir: Path = ROOT / "sql") -> dict:
    """Return {query_name: sql_text} for every named query, in file order."""
    queries = {}
    for path in sorted(sql_dir.glob("*.sql")):
        parts = re.split(r"^-- name:\s*(\w+)\s*$", path.read_text(), flags=re.M)
        for name, body in zip(parts[1::2], parts[2::2]):
            queries[name] = body.strip().rstrip(";")
    return queries


def run(name: str, conn: sqlite3.Connection, queries: dict) -> pd.DataFrame:
    return pd.read_sql_query(queries[name], conn)


if __name__ == "__main__":
    queries = load_queries()
    names = sys.argv[1:] or list(queries)
    pd.set_option("display.width", 200, "display.max_columns", 20)
    with sqlite3.connect(DB_PATH) as conn:
        for name in names:
            print(f"\n=== {name} ===")
            print(run(name, conn, queries).to_string(index=False))
