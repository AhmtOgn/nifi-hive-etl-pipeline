# Hive Setup (local, WSL)

- Hive 4.0.1 in `/usr/local/hive`, Java 11 pinned in `conf/hive-env.sh`
  (default shell Java is 17; NiFi will use 21 — each service pins its own JDK).
- Metastore DB: local MySQL `metastore_db`, user `hive` (privileges only on this DB).
- Config: copy `config/hive-site.example.xml` to `$HIVE_HOME/conf/hive-site.xml` and set the password.
- Init (once): `schematool -initSchema -dbType mysql`
- Start / stop: `scripts/start-hive.sh`, `scripts/stop-hive.sh` (logs in `~/hive-logs/`)
- Connect: `beeline -u jdbc:hive2://localhost:10000 -n $USER`
- PATH: `$HIVE_HOME/bin` must come **before** Spark's bin — Spark ships its own beeline (Hive 2.3.9).