# Reconcile Transactions

Fix /app/reconcile.py so it correctly reconciles a payment CSV and prints a JSON summary.

## CLI

Run the script like this:

bash
python /app/reconcile.py --input /path/to/file.csv


## Input CSV format

The CSV has this header:

tx_id,timestamp,amount,status

Field meaning:
- tx_id: transaction id (string)
- timestamp: ISO-8601 datetime (may include timezone, e.g. Z, +00:00, -05:00)
- amount: numeric value
- status: one of VALID, FAILED, PENDING

## Business rules

1. Only rows with status VALID contribute to valid_count and total_valid_amount.
2. Rows with status FAILED contribute to failed_count.
3. Rows with status PENDING are ignored in all totals.
4. Malformed rows (missing required fields or non-numeric amount) must be skipped.
5. If the same tx_id appears more than once, keep only the row with the latest timestamp after normalizing timezones. Deduplication happens before status counting. So if the latest row is PENDING, that tx_id contributes to none of the totals (do not fall back to an older row).
6. Print exactly one JSON object to stdout with these keys:
   - total_valid_amount (number)
   - valid_count (integer)
   - failed_count (integer)

## Notes

- Do not hardcode answers.
- The verifier checks output behavior on hidden test inputs.
A sample file is available at `/app/sample_input.csv`. Test your fix before finishing.
