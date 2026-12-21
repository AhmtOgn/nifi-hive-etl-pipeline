#!/usr/bin/env bash
# Run on etl-mongo after copying data/clean/expense.csv to the home directory.
# Data is passed with --file (not a pipe) so that stdin stays free for the password prompt.
set -euo pipefail
tail -n +2 expense.csv > expense_noheader.csv
mongoimport \
  --username admin --authenticationDatabase admin \
  --db big25 --collection expense \
  --type csv --columnsHaveTypes \
  --fields "empno.int32(),date_time.string(),description.string(),type.string(),count.int32(),payment.double()" \
  --file expense_noheader.csv