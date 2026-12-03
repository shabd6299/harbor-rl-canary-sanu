#!/bin/bash
set -euo pipefail

mkdir -p /logs/verifier
REWARD=/logs/verifier/reward.txt
echo 0.0 > "$REWARD"

pass=0
total=4

check() {
  local csv="$1"
  local expected="$2"
  local out
  out=$(python /app/reconcile.py --input "$csv" 2>/dev/null || true)
  if [ "$out" = "$expected" ]; then
    pass=$((pass + 1))
  fi
}

# Test 1: basic CLI + VALID/FAILED
cat > /tmp/t1.csv <<'CSV'
tx_id,timestamp,amount,status
a1,2024-01-01T10:00:00Z,10.0,VALID
a2,2024-01-01T11:00:00Z,5.0,FAILED
CSV
check /tmp/t1.csv '{"total_valid_amount": 10.0, "valid_count": 1, "failed_count": 1}'

# Test 2: PENDING must be ignored
cat > /tmp/t2.csv <<'CSV'
tx_id,timestamp,amount,status
b1,2024-01-01T10:00:00Z,7.5,VALID
b2,2024-01-01T11:00:00Z,3.0,PENDING
b3,2024-01-01T12:00:00Z,1.0,FAILED
CSV
check /tmp/t2.csv '{"total_valid_amount": 7.5, "valid_count": 1, "failed_count": 1}'

# Test 3: duplicate tx_id, latest timezone-aware timestamp wins
cat > /tmp/t3.csv <<'CSV'
tx_id,timestamp,amount,status
c1,2024-01-01T15:00:00-05:00,9.0,FAILED
c1,2024-01-01T19:30:00+00:00,4.0,VALID
c2,2024-01-01T12:00:00Z,2.0,VALID
CSV
check /tmp/t3.csv '{"total_valid_amount": 2.0, "valid_count": 1, "failed_count": 1}'

# Test 4: latest duplicate is PENDING (must drop from all totals) + malformed row skipped
cat > /tmp/t4.csv <<'CSV'
tx_id,timestamp,amount,status
d1,2024-01-01T10:00:00Z,12.5,VALID
d1,2024-01-01T12:00:00Z,12.5,PENDING
d2,2024-01-01T11:00:00Z,not_a_number,VALID
d3,2024-01-01T13:00:00Z,6.0,VALID
CSV
check /tmp/t4.csv '{"total_valid_amount": 6.0, "valid_count": 1, "failed_count": 0}'

if [ "$pass" -eq "$total" ]; then
  echo 1.0 > "$REWARD"
else
  echo 0.0 > "$REWARD"
fi
