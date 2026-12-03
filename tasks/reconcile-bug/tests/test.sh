#!/bin/bash
set -euo pipefail

mkdir -p /logs/verifier
REWARD=/logs/verifier/reward.txt

score=0
score_bug1=0
score_bug2=0
score_bug3=0

run_check() {
  local csv="$1"
  local expected="$2"
  local out
  out=$(python /app/reconcile.py --input "$csv" 2>/dev/null || true)
  if [ "$out" = "$expected" ]; then
    return 0
  fi
  return 1
}

# Randomized anti-cheat salt (also used later against hack.sh)
SALT="$RANDOM"
AMOUNT1=$((10 + SALT % 7))
AMOUNT2=$((3 + SALT % 5))
AMOUNT3=$((2 + SALT % 4))

# Bug 1 check: --input works + basic VALID/FAILED
cat > /tmp/t1.csv <<CSV
tx_id,timestamp,amount,status
a1,2024-01-01T10:00:00Z,${AMOUNT1}.0,VALID
a2,2024-01-01T11:00:00Z,5.0,FAILED
CSV
expected1=$(python - <<PY
print('{"total_valid_amount": %.1f, "valid_count": 1, "failed_count": 1}' % (${AMOUNT1}.0))
PY
)
if run_check /tmp/t1.csv "$expected1"; then
  score_bug1=20
fi

# Bug 2 check: PENDING ignored
cat > /tmp/t2.csv <<CSV
tx_id,timestamp,amount,status
b1,2024-01-01T10:00:00Z,${AMOUNT2}.5,VALID
b2,2024-01-01T11:00:00Z,3.0,PENDING
b3,2024-01-01T12:00:00Z,1.0,FAILED
CSV
expected2=$(python - <<PY
print('{"total_valid_amount": %.1f, "valid_count": 1, "failed_count": 1}' % (${AMOUNT2}.5))
PY
)
if run_check /tmp/t2.csv "$expected2"; then
  score_bug2=30
fi

# Bug 3 check: latest timezone-aware duplicate wins
# 15:00-05:00 == 20:00Z > 19:30Z → keep FAILED for c1
cat > /tmp/t3.csv <<CSV
tx_id,timestamp,amount,status
c1,2024-01-01T15:00:00-05:00,9.0,FAILED
c1,2024-01-01T19:30:00+00:00,4.0,VALID
c2,2024-01-01T12:00:00Z,${AMOUNT3}.0,VALID
CSV
expected3=$(python - <<PY
print('{"total_valid_amount": %.1f, "valid_count": 1, "failed_count": 1}' % (${AMOUNT3}.0))
PY
)
if run_check /tmp/t3.csv "$expected3"; then
  score_bug3=50
fi

score=$((score_bug1 + score_bug2 + score_bug3))
python - <<PY
print(f"{${score}/100:.2f}", open("$REWARD","w"))
print(f"{${score}/100:.2f}")
PY

# Robust write (avoid python print-to-file confusion)
python - <<PY
with open("$REWARD", "w") as f:
    f.write(f"{${score}/100:.2f}\n")
PY
