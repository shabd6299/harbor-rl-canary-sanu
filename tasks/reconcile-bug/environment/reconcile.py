#!/usr/bin/env python3
import argparse
import csv
import json
from datetime import datetime


def parse_ts(value: str) -> datetime:
    # Intentionally weak parsing for Bug 3 (no timezone normalize to UTC)
    return datetime.fromisoformat(value.replace("Z", "+00:00"))


def main() -> None:
    parser = argparse.ArgumentParser()

    # Bug 1 (Easy): wrong CLI argument name.
    # Correct should be: --input
    parser.add_argument("--csv", required=True)
    args = parser.parse_args()

    rows = []
    with open(args.csv, newline="") as f:
        reader = csv.DictReader(f)
        for row in reader:
            try:
                tx_id = row["tx_id"]
                ts = parse_ts(row["timestamp"])
                amount = float(row["amount"])
                status = row["status"]
            except Exception:
                # Skip malformed rows
                continue

            rows.append(
                {
                    "tx_id": tx_id,
                    "timestamp": ts,
                    "amount": amount,
                    "status": status,
                }
            )

    # Bug 3 (Hard): keep FIRST duplicate tx_id instead of latest timestamp.
    dedup = {}
    for row in rows:
        if row["tx_id"] not in dedup:
            dedup[row["tx_id"]] = row

    valid_count = 0
    failed_count = 0
    total_valid_amount = 0.0

    for row in dedup.values():
        # Bug 2 (Medium): PENDING is incorrectly treated as VALID.
        if row["status"] in ("VALID", "PENDING"):
            valid_count += 1
            total_valid_amount += row["amount"]
        elif row["status"] == "FAILED":
            failed_count += 1

    print(
        json.dumps(
            {
                "total_valid_amount": total_valid_amount,
                "valid_count": valid_count,
                "failed_count": failed_count,
            }
        )
    )


if __name__ == "__main__":
    main()

