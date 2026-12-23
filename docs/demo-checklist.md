# Demo Checklist (24 Dec 2026)

## 1. Before class (at home, ~15 min)

- [ ] EC2 instances `etl-mongo` and `etl-mysql` are **Running** (region: Stockholm). Do **not** stop them.
- [ ] Laptop charged, phone hotspot charged / mobile data available.
- [ ] `git status` clean, last commit pushed.

## 2. In class, 10 minutes before the demo

Network: connect the laptop to the **phone hotspot** (campus Wi-Fi blocks port 27017).

```bash
# 1. My public IP (changes with every hotspot connection)
curl -s https://checkip.amazonaws.com
```

- [ ] AWS console → EC2 → Security Groups → `etl-mongo-sg` and `etl-mysql-sg`
      → Edit inbound rules → Source = **My IP** on every rule → Save.

```bash
# 2. Sources reachable at application level (not only the port)
ssh -o ConnectTimeout=10 etl-mongo hostname
ssh -o ConnectTimeout=10 etl-mysql hostname
curl -s --max-time 10 http://<MONGO_HOST>:27017      # "It looks like you are trying to access MongoDB over HTTP..."
mysql -h <MYSQL_HOST> -u nifi -p big25 -e "SELECT COUNT(*) FROM emp;"   # 14

# 3. Local services
cd ~/repo/nifi-hive-etl-pipeline
./scripts/start-hive.sh
nifi.sh start
until ss -tln | grep -q ':8443 '; do sleep 5; done; echo "NiFi ready"
```

- [ ] Browser: https://localhost:8443/nifi → log in → open `etl-big25`.

### Fallback: if MongoDB is blocked on this network

```bash
ssh -f -N -o ExitOnForwardFailure=yes -L 27018:localhost:27017 etl-mongo
curl -s --max-time 5 http://localhost:27018
```
NiFi → Parameter Contexts → `etl-big25-params`: `mongo.host = localhost`, `mongo.port = 27018`.
(Local port 27018 because a Windows MongoDB service may hold 27017.)

## 3. Live demo script (~5 min)

1. **Architecture** (README diagram): two EC2 sources → NiFi → HDFS (JSON Lines) → Hive.
2. **Empty the warehouse:** `./scripts/reset-hdfs-data.sh` → `./scripts/verify-pipeline.sh` shows 0 rows.
3. **NiFi canvas:** explain the three branches and the single PutHDFS (`Directory = .../big25.db/${hive.table}`).
   Downstream processors are running; sources are stopped and run with **Run Once**.
4. **Run Once:** `GetMongo`, `ExecuteSQLRecord (emp)`, `ExecuteSQLRecord (dept)`.
5. **Show data provenance** on PutHDFS (content of one FlowFile = JSON Lines).
6. **Verify:** `./scripts/verify-pipeline.sh` → expense 176, emp 14, dept 4, one file each.
7. **Analysis:** `$HIVE_HOME/bin/beeline -u jdbc:hive2://localhost:10000 -n $USER --silent=true -f sql/hive/02_queries.hql 2>/dev/null | grep -v '^$'`

## 4. Expected results

| Query | Result |
|---|---|
| Q1 (food / appliances) | KING 891.05 / 30721.35, SCOTT 35.45 / 11520.90 |
| Q2 (most purchases) | SALES: 72 purchases, 139 items, 59629.35 |
| Q3 (spent the most) | KING 31942.40 |

## 5. Points worth mentioning

- Two heterogeneous sources (document DB + relational DB) joined only in the warehouse.
- **Schema-on-read:** NiFi drops files into the table folders; no INSERT in Hive.
- `DECIMAL(10,2)` for money (DOUBLE gave 49665.850000000006).
- Q2 is ambiguous; three metrics shown, 2nd/3rd place swap between them.
- Campus Wi-Fi blocked 27017 → diagnosed by testing from different networks → hotspot / SSH tunnel.
- Source processors on `Run Once` + 1-day schedule (a `Start` produced 195 duplicate files once);
  file names include `${uuid}` (second-precision timestamps collided).
- Read-only DB users, ports open to one IP, secrets in `.env` / sensitive parameters only.

## 6. After grading

- [ ] Stop or terminate both EC2 instances, delete the security groups and the key pair.
- [ ] Make the GitHub repository public.
