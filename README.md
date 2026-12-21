# NiFi → Hive ETL Pipeline

Batch ETL pipeline that collects data from two heterogeneous sources —
**MongoDB** and **MySQL** running on separate AWS EC2 instances — with
**Apache NiFi**, lands it in **HDFS** as JSON Lines, and analyzes it with
**HiveQL** joins in **Apache Hive**.

> Course project for **SWE307 Big Data**, Sakarya University (Fall 2026).
> For the streaming version of the same dataset (Kafka → Spark → Cassandra),
> see [Distributed-Expense-Pipeline](https://github.com/AhmtOgn/Distributed-Expense-Pipeline).

## Architecture

```
 AWS EC2 (eu-north-1)                          Local machine (WSL2)
┌──────────────────────┐
│ etl-mongo            │  :27017
│ MongoDB 8            │─────────┐            ┌─────────────────────────────────────┐
│ big25.expense (176)  │         │            │                                     │
└──────────────────────┘         ├──────────► │  NiFi ──► HDFS ◄── Hive ──► HiveQL  │
┌──────────────────────┐         │            │           (JSON)   (metastore:      │
│ etl-mysql            │  :3306  │            │                     local MySQL)    │
│ MariaDB 10.5         │─────────┘            │                                     │
│ big25.emp (14)       │                      └─────────────────────────────────────┘
│ big25.dept (4)       │
└──────────────────────┘
```

- **Sources:** expenses in MongoDB, employees and departments in MySQL
  (read-only `nifi` users, ports open to a single IP).
- **NiFi** extracts both sources and writes JSON Lines files to HDFS.
- **Hive** external tables (`big25.expense`, `big25.emp`, `big25.dept`) read
  those files with a JSON SerDe (schema-on-read).

## Tech Stack

| Layer | Technology | Version |
|---|---|---|
| Source DB 1 | MongoDB on Amazon Linux 2023 (EC2) | 8.0 |
| Source DB 2 | MariaDB on Amazon Linux 2023 (EC2) | 10.5 |
| ETL | Apache NiFi | 2.13.0 (Java 21) |
| Storage | Apache Hadoop HDFS | 3.3.4 (Java 11) |
| Warehouse | Apache Hive + MySQL metastore | 4.0.1 (Java 11) |
| Environment | Windows 11 + WSL2 (Ubuntu) | — |

## Repository Structure

```
├── data/
│   ├── raw/                 # original CSV files from the course (never edited)
│   └── clean/               # output of scripts/clean_data.sh
├── scripts/
│   ├── clean_data.sh        # fixes separators and NULL markers in the CSVs
│   ├── make_test_fixtures.py# JSON Lines fixtures to test Hive without NiFi
│   ├── start-hive.sh        # starts HDFS, Hive Metastore and HiveServer2
│   ├── stop-hive.sh
│   └── install-nifi-nars.sh # adds the Hadoop processors missing in NiFi 2.x
├── sql/
│   ├── mongo/               # expense import script
│   ├── mysql/               # schema and read-only user
│   └── hive/                # external tables and analytical queries
├── nifi/flows/              # exported NiFi flow definitions
├── config/                  # config templates (no secrets)
└── docs/                    # setup guides and lessons learned
```

## Analytical Questions

Queries are in [`sql/hive/02_queries.hql`](sql/hive/02_queries.hql).

1. **Who (by name) spends how much on food and appliances?**
2. **Which department made the most purchases?** — ambiguous, so transactions,
   items and money spent are all reported. SALES leads on every metric; 2nd and
   3rd place swap between RESEARCH and ACCOUNTING depending on the metric.
3. **Who spent the most?** — KING (31,942.40).

Monetary columns use `DECIMAL(10,2)`, not `DOUBLE`, to avoid floating-point
errors in sums.

## Getting Started

1. Prepare data: `./scripts/clean_data.sh`
2. Set up the sources on EC2: [AWS](docs/aws-setup.md),
   [MongoDB](docs/mongodb-setup.md), [MariaDB](docs/mysql-setup.md)
3. Set up Hive locally: [Hive](docs/hive-setup.md), then `./scripts/start-hive.sh`
4. Create the Hive tables:
   `$HIVE_HOME/bin/beeline -u jdbc:hive2://localhost:10000 -n $USER -f sql/hive/01_create_tables.hql`
5. Set up NiFi and run the flows: [NiFi](docs/nifi-setup.md)
6. Run the analysis:
   `$HIVE_HOME/bin/beeline -u jdbc:hive2://localhost:10000 -n $USER --silent=true -f sql/hive/02_queries.hql`

Secrets (IPs, passwords) live in `.env` (git-ignored). See `.env.example`.

## Status

- [x] Project structure
- [x] Data preparation
- [x] EC2 + MongoDB / MySQL
- [x] Hive setup
- [x] Hive tables and analytical queries (verified with test fixtures)
- [ ] NiFi installation
- [ ] NiFi flows (MongoDB → HDFS, MySQL → HDFS)
- [ ] End-to-end run with real data

## Documentation

- [AWS setup](docs/aws-setup.md)
- [MongoDB setup](docs/mongodb-setup.md)
- [MariaDB setup](docs/mysql-setup.md)
- [Hive setup](docs/hive-setup.md)
- [NiFi setup](docs/nifi-setup.md)
- [Lessons learned](docs/lessons-learned.md) — problems met, root causes and how to diagnose each class of problem