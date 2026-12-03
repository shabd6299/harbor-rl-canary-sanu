#!/bin/bash
set -euo pipefail

cat > /app/reconcile.py <<'PY'
#!/usr/bin/env python3
import argparse
import csv
import json
from datetime import datetime, timezone

def parse_ts(value: str) -> datetime:
    dt = datetime.fromisoformat(value.replace("Z", "+00:00"))
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)
    return dt.astimezone(timezone.utc)

def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", required=True)
    args = parser.parse_args()

    rows = []
    with open(args.input, newline="") as f:
        reader = csv.DictReader(f)
        for row in reader:
            try:
                amount = float(row["amount"])
                status = row["status"]
                tx_id = row["tx_id"]
                ts = parse_ts(row["timestamp"])
            except Exception:
                continue
            rows.append({"tx_id": tx_id, "timestamp": ts, "amount": amount, "status": status})

    dedup = {}
    for row in rows:
        prev = dedup.get(row["tx_id"])
        if prev is None or row["timestamp"] > prev["timestamp"]:
            dedup[row["tx_id"]] = row

    valid_count = 0
    failed_count = 0
    total_valid_amount = 0.0

    for row in dedup.values():
        if row["status"] == "VALID":
            valid_count += 1
            total_valid_amount += row["amount"]
        elif row["status"] == "FAILED":
            failed_count += 1

    print(json.dumps({
        "total_valid_amount": total_valid_amount,
        "valid_count": valid_count,
        "failed_count": failed_count,
    }))

if __name__ == "__main__":
    main()
PY
