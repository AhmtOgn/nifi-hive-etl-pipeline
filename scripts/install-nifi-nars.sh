#!/usr/bin/env bash
# NiFi 2.x does not bundle the Hadoop processors (PutHDFS).
# Downloads them from Maven Central into NiFi's hot-loading extensions folder.
set -euo pipefail
V="${NIFI_VERSION:-2.13.0}"
cd "$NIFI_HOME/extensions"
for nar in nifi-hadoop-nar nifi-hadoop-libraries-nar; do
  wget -nc "https://repo1.maven.org/maven2/org/apache/nifi/$nar/$V/$nar-$V.nar"
done
ls -lh
