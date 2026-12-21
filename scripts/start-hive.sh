#!/usr/bin/env bash
# Starts HDFS (if needed), Hive Metastore and HiveServer2 in the background.
set -euo pipefail
LOG_DIR="$HOME/hive-logs"
mkdir -p "$LOG_DIR"

if ! jps | grep -q NameNode; then
  echo "Starting HDFS..."
  start-dfs.sh
fi

if ! ss -tln | grep -q ':9083 '; then
  echo "Starting Hive Metastore..."
  nohup hive --service metastore > "$LOG_DIR/metastore.log" 2>&1 &
  until ss -tln | grep -q ':9083 '; do sleep 3; done
fi

if ! ss -tln | grep -q ':10000 '; then
  echo "Starting HiveServer2 (takes 1-2 minutes)..."
  nohup hive --service hiveserver2 > "$LOG_DIR/hiveserver2.log" 2>&1 &
  until ss -tln | grep -q ':10000 '; do sleep 5; done
fi

echo "Hive is ready: beeline -u jdbc:hive2://localhost:10000 -n $USER"