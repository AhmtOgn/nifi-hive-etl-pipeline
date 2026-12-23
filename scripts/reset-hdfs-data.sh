#!/usr/bin/env bash
# Removes the data files under the Hive tables (tables and folders stay).
# Use before a fresh NiFi run so that rows are not counted twice.
set -euo pipefail
W=/user/hive/warehouse/big25.db
# Quoted so that HDFS, not the local shell, expands the wildcard.
hdfs dfs -rm -f -skipTrash "$W/*/*.json" || true
hdfs dfs -ls -R "$W"
