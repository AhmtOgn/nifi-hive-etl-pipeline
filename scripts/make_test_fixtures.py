#!/usr/bin/env python3
"""Builds JSON Lines test fixtures from data/clean/*.csv.

These files imitate what the NiFi flows will write to HDFS, so the Hive
tables and queries can be tested before NiFi is ready. Test data only:
the real pipeline is NiFi.
"""
import csv
import json
from pathlib import Path

CLEAN = Path("data/clean")
OUT = Path("tests/fixtures")


def num(value, cast):
    # "\N" (MySQL NULL marker) and empty strings become JSON null
    return None if value in ("", r"\N") else cast(value)


SCHEMAS = {
    "expense": {"empno": int, "date_time": str, "description": str,
                "type": str, "count": int, "payment": float},
    "emp": {"empno": int, "ename": str, "job": str, "mgr": int,
            "hiredate": str, "sal": float, "comm": float,
            "deptno": int, "img": str},
    "dept": {"deptno": int, "dname": str, "loc": str},
}


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for table, schema in SCHEMAS.items():
        src = CLEAN / f"{table}.csv"
        dst = OUT / f"{table}.json"
        with src.open() as f, dst.open("w") as out:
            rows = 0
            for row in csv.DictReader(f):
                record = {col: num(row[col], cast) for col, cast in schema.items()}
                out.write(json.dumps(record) + "\n")
                rows += 1
        print(f"{dst}: {rows} rows")


if __name__ == "__main__":
    main()