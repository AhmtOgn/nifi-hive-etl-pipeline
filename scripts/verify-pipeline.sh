#!/usr/bin/env bash
# Prints files per table in HDFS and row counts in Hive.
set -euo pipefail
W=/user/hive/warehouse/big25.db
for t in expense emp dept; do
  n=$(hdfs dfs -ls "$W/$t" 2>/dev/null | grep -c '\.json$' || true)
  echo "$t: $n file(s) in HDFS"
done
"$HIVE_HOME/bin/beeline" -u jdbc:hive2://localhost:10000 -n "$USER" --silent=true -e "
USE big25;
SELECT 'expense' AS tbl, COUNT(*) AS row_count FROM expense
UNION ALL SELECT 'emp',  COUNT(*) FROM emp
UNION ALL SELECT 'dept', COUNT(*) FROM dept;" 2>/dev/null | grep -v '^$'
echo "Expected: expense 176, emp 14, dept 4 (one file per table)"
