# Lessons Learned

Problems met while building this pipeline, why they happened, and — most
importantly — the general class each one belongs to, with the habit or tool
that diagnoses that class. The fix solves today's problem; the class and the
tool solve the next one.

Format of each entry: **Symptom → Root cause → Fix → Class / Diagnostic**.

---

## 1. Data preparation

| # | Symptom | Root cause | Fix | Class / Diagnostic |
|---|---|---|---|---|
| 1.1 | (Prevented) Field names like `" type"` with a leading space; queries return nothing, no error | `expense.csv` uses `", "` as separator | `sed 's/, /,/g'` in `scripts/clean_data.sh` | **Silent data-format errors.** Inspect raw bytes before importing: `head -3 file \| cat -A` |
| 1.2 | Instructor's import showed `Warnings: 11` | Empty fields and `\000` loaded as `0` / NUL instead of NULL | Convert them to `\N` (MySQL NULL marker) during cleaning → `Warnings: 0` | **NULL vs 0 are different facts** ("unknown/none" vs "zero"). Always ask what the absence of a value means |
| 1.3 | (Design) Raw data must stay reproducible | — | `data/raw` is never edited; `data/clean` is produced by a script | **Immutable raw data** (bronze → silver → gold) |

## 2. AWS and networking

| # | Symptom | Root cause | Fix | Class / Diagnostic |
|---|---|---|---|---|
| 2.1 | Security group name `sg-...` rejected | `sg-` prefix is reserved for AWS-generated IDs | Name it `etl-mongo-sg` | Read naming rules of the platform |
| 2.2 | Instances created in Stockholm instead of Frankfurt | Region selector not checked before launching | Kept Stockholm (no real impact), documented it | **"My resource disappeared"** → check the region first |
| 2.3 | `ssh: Could not resolve hostname etl-mongo` | `~/.ssh/config` did not exist; SSH treated the alias as a DNS name | Create `~/.ssh/config` with `Host` aliases | Read the error literally: "resolve hostname" = name lookup, not network |
| 2.4 | `Connection timed out` on port 22 | Public IP changed (campus Wi-Fi ↔ hotspot); security group still allowed the old IP | Re-select **My IP** in both security groups | **A layer silently drops packets.** Test layer by layer: `curl -s https://checkip.amazonaws.com` (my IP), `ssh -T git@github.com` (does the network allow port 22?), `nc -zv <ip> 22` (is the server port reachable?) |
| 2.5 | (Prevented) `UNPROTECTED PRIVATE KEY FILE` | Windows drive (`/mnt/c`) cannot hold Linux permissions | Keep the key in WSL `~/.ssh`, `chmod 400` | Permissions depend on the filesystem: `ls -l` |
| 2.6 | `WARNING: connection is not using a post-quantum key exchange algorithm` | Client OpenSSH is newer than the server's | Accepted (low-value data); can be silenced with `WarnWeakCrypto no` | **Understand a warning before silencing it** |
| 2.7 | Download stopped at 47% after switching Wi-Fi | Network change kills open TCP connections | `wget -c` resumes; verify with `sha512sum` against the published checksum | **Interrupted long transfer** → resumable tools (`wget -c`, `curl -C -`, `rsync --partial`) + integrity check |

## 3. Source databases (MongoDB, MariaDB)

| # | Symptom | Root cause | Fix | Class / Diagnostic |
|---|---|---|---|---|
| 3.1 | `mongoimport`: "reading password from standard input" → `AuthenticationFailed` | Data was piped (`tail \| mongoimport`), so the first CSV line was read as the password | Write data to a file and pass it with `--file` | **Two things share one channel (stdin).** Read every line of the output, not only the last one |
| 3.2 | SQL with a `<PASSWORD>` placeholder ran immediately on paste | Each newline in pasted text acts as Enter | Put SQL in a file and run `mysql < file.sql` | **Interactive tools execute line by line.** Edit in an editor, run from a file |
| 3.3 | `-bash: SET: command not found` | SQL typed into bash instead of the MariaDB client | Enter `sudo mysql` first | **Know which program you are talking to** — read the prompt (`$` vs `MariaDB [...]>`) |
| 3.4 | `ERROR 1698` for root, while root *did* have a password | Auth chain `mysql_native_password OR unix_socket`: the error comes from the **last** method tried | Root not needed for the project; use `sudo mysql` (unix_socket) | **An error code reports the last step, not the whole story.** Inspect state: `SHOW CREATE USER` |
| 3.5 | Time spent fixing the root password | Not required for any project goal | Stopped, documented the decision | **Is solving this necessary for the goal?** Prioritize |
| 3.6 | (Design) NiFi needs DB access | — | Separate read-only users (`nifi`: `read` / `SELECT` only); root only local | **Least privilege** + **defense in depth** (security group + password) |

## 4. Git and secrets

| # | Symptom | Root cause | Fix | Class / Diagnostic |
|---|---|---|---|---|
| 4.1 | `.env.example` appeared as modified | Real secrets were written into the template instead of `.env` | Move values to `.env`, `git restore .env.example` | **Template vs real config.** Check history: `git log -p -S "PASSWORD=" -- .env.example` |
| 4.2 | `git check-ignore -v` printed a line for a file that is **not** ignored | `-v` also prints negation rules (`!config/*.example.xml`) | Read the `!`; confirm with exit code | **Misreading tool output.** Use exit codes: `git check-ignore -q f; echo $?` (0 = ignored, 1 = not) |
| 4.3 | Passwords in shell / client history | Commands containing secrets are recorded | `history -c && history -w`, `rm ~/.mysql_history` | Secrets leak through history and logs |

## 5. Local environment (WSL, Java, PATH)

| # | Symptom | Root cause | Fix | Class / Diagnostic |
|---|---|---|---|---|
| 5.1 | (Prevented) Hive would not start on Java 17 | Hive 4.0.1 needs Java 8/11; NiFi needs 21; shell default is GraalVM 17 | Each service pins its JDK: `hadoop-env.sh`, `hive-env.sh`, `nifi-env.sh` | **Configuration belongs to the service, not to the terminal** |
| 5.2 | `hive: command not found` | Terminal opened before `~/.bashrc` was edited | `source ~/.bashrc` or open a new terminal | **Config file vs running process.** `echo $VAR` shows the live state |
| 5.3 | Beeline reported version 2.3.9 against Hive 4.0.1 | Spark ships its own `beeline`; it came first in `PATH` | Put `$HIVE_HOME/bin` first; in scripts call `$HIVE_HOME/bin/beeline` | **Two versions of the same command.** `which -a beeline`, `--version`. When it recurs, remove the condition (absolute path), not the symptom |
| 5.4 | Same directory listed 3× by `which -a` | `source ~/.bashrc` re-prepends to `PATH` each time | New terminal | **Non-idempotent configuration.** `echo $PATH \| tr ':' '\n' \| sort \| uniq -c` |
| 5.5 | `SLF4J: Class path contains multiple SLF4J bindings` | Hive and Hadoop each bring a logging binding | Harmless, ignored | **Classpath dependency conflict** (the fatal version: Guava `NoSuchMethodError`). Compare `lib/` folders; in Maven: `mvn dependency:tree` |
| 5.6 | `Access denied for user 'local-pc'@'localhost' (using password: NO)` | No `-u` and no `~/.my.cnf` → client used the Linux user name | `mysql -u hive -p ...` | **Where does a client take its identity from?** `mysql --print-defaults` |
| 5.7 | Beeline stuck at "Connecting..." | Closing the terminals killed the foreground Hive services (SIGHUP) | `scripts/start-hive.sh` (uses `nohup`) | **Process lifetime tied to the session.** `jps`, `ss -tln`; tools: `nohup`, `tmux`, `systemd` |
| 5.8 | `^[[200~` appeared in the terminal | Bracketed-paste markers not handled by the shell | Open a new terminal | Terminal escape sequences |
| 5.9 | `hdfs dfs -rm .../*/file` with an unquoted `*` | The local shell tries to expand `*` before HDFS sees it | Quote remote globs: `'/path/*/file'` | **Who expands the wildcard?** `echo` the command first |

## 6. Hive

| # | Symptom | Root cause | Fix | Class / Diagnostic |
|---|---|---|---|---|
| 6.1 | `File .../02_queries.hql does not exist` | The file had not been created | Create it, then run | **Assuming a step was done.** `ls` before running; in scripts `[ -f file ] \|\| exit 1` |
| 6.2 | `return code 1 from ...MapredLocalTask` on JOIN queries | Map-side join's local child JVM crashed with a `NullPointerException` (Java 11 gives no detail) | `SET hive.auto.convert.join=false;` (shuffle join) — same as the instructor's slide | **Generic client error, real cause in server logs** (`~/hive-logs/hiveserver2.log`, `/tmp/$USER/hive.log`). Read stack traces bottom-up; Java 14+ has helpful NPE messages |
| 6.3 | (Prevented) `ACCOUNTING = 49665.850000000006` | Money summed as floating point (`DOUBLE`) | `DECIMAL(10,2)` columns → `49665.85` | **Never store money as float/double** (`DECIMAL`, Java `BigDecimal`). Long tails like `...0006` reveal it |
| 6.4 | Deleting a file emptied the table | Hive is schema-on-read: a table is a folder of files | Expected behaviour (external tables) | **Schema-on-write (MySQL) vs schema-on-read (Hive)** |
| 6.5 | "Which department made the most purchases?" | Ambiguous: transactions, items or money; 2nd and 3rd place swap depending on the metric | Show all three metrics, rank by transactions | **Ambiguous requirement** → make the interpretations visible instead of silently choosing one |
| 6.6 | ALLEN / FORD appliances = `0.00`, KING's manager = `NULL` | Different meanings of "missing" | `ELSE 0` in conditional aggregation (no purchases = spent 0) | Same question as 1.2: what does absence mean here? |

---

## Principles that came out of these lessons

1. **Test each layer in isolation with known input.** Hive was verified with
   hand-made fixtures (`scripts/make_test_fixtures.py`) before NiFi existed, so
   any later error is known to be on the NiFi side.
2. **Build backwards from the sink.** Define the target format (JSON Lines,
   column names, HDFS paths) first; upstream components only have to match it.
3. **Idempotency.** Scripts and pipelines must be safe to run twice
   (`start-hive.sh`, `wget -nc`, ETL runs that do not duplicate data).
4. **Least privilege and defense in depth.** Read-only users, ports open to one
   IP, passwords on every database.
5. **Secrets never enter Git.** `.env` / `.env.example`, `*.example.xml`
   templates, check with `git status` before every commit.
6. **Document the *why*.** Comments explain decisions (`--file` instead of a
   pipe, `auto.convert.join=false`), so nobody "simplifies" them back into bugs.
7. **Measure, don't guess.** `jps`, `ss -tln`, `which -a`, `curl checkip`,
   exit codes, server logs.
## 7. NiFi and networks (added on day 3)

| # | Symptom | Root cause | Fix | Class / Diagnostic |
|---|---|---|---|---|
| 7.1 | GetMongo: `MongoSocketReadTimeoutException: Read timed out` | Campus Wi-Fi let the TCP handshake through but cut traffic on port 27017 | Phone hotspot (direct) or SSH tunnel | **"Port open" ≠ "service answers".** `nc -z` tests only TCP; test the application: `curl http://<host>:27017` (MongoDB answers with a text message). Compare from different networks |
| 7.2 | `connect timed out` vs `Read timed out` | First: nothing answered (firewall drop). Second: connection made, no reply | Read the exact exception | Two kinds of timeouts point to different layers |
| 7.3 | `ssh -L 27017:...`: `Address already in use`, but `ss` showed nothing | A Windows MongoDB service held 127.0.0.1:27017; WSL mirrored networking shares localhost | Tunnel on local port 27018 | **"localhost" may not be where you think.** Check both sides: `ss -tlnp` (Linux), `netstat -ano` (Windows) |
| 7.4 | `ssh -f` stayed in the background although forwarding failed | Default behaviour | `-o ExitOnForwardFailure=yes` | **Fail loudly, not silently** |
| 7.5 | `mysql.host` parameter set to `<MY_PUBLIC_IP>/32` | Own IP (security-group source, CIDR) confused with the server IP | Server public IP, no CIDR | **Source vs destination address.** Ask "whose address is this?" |
| 7.6 | 195 files / 34,320 rows instead of 176 | GetMongo was started (`Start`) instead of `Run Once`; schedule was `0 sec` | Delete files; `Run Once`; Run Schedule = `1 day` | **Non-idempotent re-runs.** Count files and rows after every run. **Fail-safe design**: limit the damage of a wrong click |
| 7.7 | 348 FlowFiles in the failure funnel | Second-precision file names collided (several runs per second), conflict strategy = fail | `filename = ..._${uuid}.json` | **Timestamp-based IDs collide under load** (why UUID / ObjectId add random bits). The funnel made the failures visible instead of silently dropping them |
| 7.8 | `wc -l` gave 175 per file for 176 records | NiFi's JSON writer adds no trailing newline after the last record | Count records, not newlines: `grep -o '"empno"' \| wc -l` | Same class as missing final newline (4.4) |
| 7.9 | `cat: Unable to write to output stream` ×N | `head` closed the pipe (SIGPIPE) while `hdfs dfs -cat` kept writing | Harmless; use `hdfs dfs -head <file>` | Broken pipe from the reader side |
| 7.10 | (Prevented) `sal` written as `"800.00"` (string) | `ExecuteSQLRecord` writes DECIMAL as text unless *Use Avro Logical Types* = true | Set it to true | Types must survive every hop |
| 7.11 | (Prevented) dept rows in the emp table | Copied UpdateAttribute kept `hive.table = emp` | Change every field after copying | **Copy-paste errors**; verify output location (`hdfs dfs -ls -R`) |

**End-to-end check:** the three queries on the real pipeline returned exactly the
same numbers as on the hand-made fixtures → every layer (import, NiFi conversion,
types, HDFS paths) carried the data without changing it (regression test).
