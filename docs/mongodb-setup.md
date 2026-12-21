# MongoDB Setup (etl-mongo)

1. Add the official MongoDB 8.0 repository for Amazon Linux 2023
   (`/etc/yum.repos.d/mongodb-org-8.0.repo`).
2. Install: `mongodb-mongosh-shared-openssl3`, then `mongodb-org`.
3. Start the service: `sudo systemctl enable --now mongod`.
4. Create users in the `admin` database:
   - `admin` → role `root` (setup and import only)
   - `nifi`  → role `read` on `big25` (used by NiFi, read-only)
5. Edit `/etc/mongod.conf`:
   - `net.bindIp: 0.0.0.0` (accept remote connections; access limited by the security group)
   - `security.authorization: enabled`
6. Restart: `sudo systemctl restart mongod`.
7. Import data: `sql/mongo/import_expense.sh` → 176 documents in `big25.expense`.