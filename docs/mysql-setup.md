# MariaDB Setup (etl-mysql)

1. Install and start: `sudo dnf install -y mariadb105-server`, `sudo systemctl enable --now mariadb`
2. Harden: `sudo mysql_secure_installation` (unix_socket auth, no anonymous users, no test DB)
3. Root logs in only locally via `sudo mysql` (unix_socket). Remote access uses the `nifi` user only.
4. Create schema and read-only user: `sudo mysql < sql/mysql/01_schema.sql`
5. Load data (dept before emp because of the foreign key):
   `sudo mysqlimport --local --ignore-lines=1 --fields-terminated-by=, big25 dept.csv emp.csv`
   → dept: 4 rows, emp: 14 rows, 0 warnings