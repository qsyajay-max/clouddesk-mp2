"""Load the four source extracts into DuckDB without transforming their values."""

import os
from pathlib import Path

import duckdb

PROJECT_DIR = Path(__file__).resolve().parents[1]
SOURCE_TABLES = ("accounts", "subscriptions", "users", "tickets")


def main():
    database = os.environ.get("CLOUDDESK_DB_PATH", "clouddesk.duckdb")
    row_counts = {}
    with duckdb.connect(database) as connection:
        connection.execute("begin transaction")
        try:
            connection.execute("create schema if not exists raw")
            for table in SOURCE_TABLES:
                csv_path = PROJECT_DIR / "data" / f"mp2_{table}.csv"
                connection.execute(
                    f"""
                    create or replace table raw.{table} as
                    select *
                    from read_csv(?, header = true, all_varchar = true)
                    """,
                    [str(csv_path)],
                )
                row_counts[table] = connection.execute(
                    f"select count(*) from raw.{table}"
                ).fetchone()[0]
            connection.execute("commit")
        except BaseException:
            connection.execute("rollback")
            raise

    for table, count in row_counts.items():
        print(f"Loaded raw.{table}: {count} rows")


if __name__ == "__main__":
    main()
