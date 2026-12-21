-- Hive external tables over JSON Lines files written to HDFS (by NiFi).
-- Run: beeline -u jdbc:hive2://localhost:10000 -n $USER -f sql/hive/01_create_tables.hql
CREATE DATABASE IF NOT EXISTS big25;
USE big25;

CREATE EXTERNAL TABLE IF NOT EXISTS expense (
  empno       INT,
  date_time   STRING,
  description STRING,
  `type`      STRING,
  `count`     INT,
  payment     DECIMAL(10,2)
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.JsonSerDe'
STORED AS TEXTFILE
LOCATION '/user/hive/warehouse/big25.db/expense';

CREATE EXTERNAL TABLE IF NOT EXISTS emp (
  empno    INT,
  ename    STRING,
  job      STRING,
  mgr      INT,
  hiredate STRING,
  sal      DECIMAL(7,2),
  comm     DECIMAL(7,2),
  deptno   INT,
  img      STRING
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.JsonSerDe'
STORED AS TEXTFILE
LOCATION '/user/hive/warehouse/big25.db/emp';

CREATE EXTERNAL TABLE IF NOT EXISTS dept (
  deptno INT,
  dname  STRING,
  loc    STRING
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.JsonSerDe'
STORED AS TEXTFILE
LOCATION '/user/hive/warehouse/big25.db/dept';