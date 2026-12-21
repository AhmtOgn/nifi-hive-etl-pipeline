# NiFi Setup (local, WSL)

- NiFi 2.13.0 in `~/nifi-2.13.0`, Java 21 pinned in `bin/nifi-env.sh`.
- Download verified with the published SHA-512 checksum (`sha512sum -c`).
- Credentials: `nifi.sh set-single-user-credentials admin <password>` (min 12 chars, kept in `.env`).
- Bundled: MongoDB, DBCP (JDBC pool) and record serialization NARs.
- Missing in NiFi 2.x: Hadoop processors (PutHDFS) → `scripts/install-nifi-nars.sh`
  downloads `nifi-hadoop-nar` and `nifi-hadoop-libraries-nar` (same version as NiFi)
  into `extensions/`, which NiFi hot-loads without a restart.
- Start / status / stop: `nifi.sh start | status | stop`
- UI: https://localhost:8443/nifi (self-signed certificate → browser warning is expected)
- Logs: `$NIFI_HOME/logs/nifi-app.log`
