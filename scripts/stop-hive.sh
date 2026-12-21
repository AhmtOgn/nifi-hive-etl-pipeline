#!/usr/bin/env bash
# Stops HiveServer2 and Hive Metastore (HDFS keeps running).
pkill -f HiveServer2 || true
pkill -f HiveMetaStore || true
echo "Hive stopped."