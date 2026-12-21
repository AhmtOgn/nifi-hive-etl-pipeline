-- Run on etl-mysql as root:  sudo mysql < 01_schema.sql
-- Replace <PASSWORD> first. Never commit the real password.
CREATE DATABASE IF NOT EXISTS big25;
USE big25;

CREATE TABLE dept (
  deptno INT PRIMARY KEY,
  dname  VARCHAR(14),
  loc    VARCHAR(13)
);

CREATE TABLE emp (
  empno    INT PRIMARY KEY,
  ename    VARCHAR(10),
  job      VARCHAR(9),
  mgr      INT NULL,
  hiredate VARCHAR(12),
  sal      DECIMAL(7,2),
  comm     DECIMAL(7,2) NULL,
  deptno   INT,
  img      VARCHAR(32),
  FOREIGN KEY (deptno) REFERENCES dept(deptno)
);

CREATE USER 'nifi'@'%' IDENTIFIED BY '<PASSWORD>';
GRANT SELECT ON big25.* TO 'nifi'@'%';