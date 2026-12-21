-- SWE307 Project 5 – analytical queries (HiveQL)
-- Run: $HIVE_HOME/bin/beeline -u jdbc:hive2://localhost:10000 -n $USER --silent=true -f sql/hive/02_queries.hql
USE big25;

-- Map-side join's local task fails in this setup (MapredLocalTask, return code 1).
-- Force common (shuffle) joins; fine for small tables, slower for large ones.
SET hive.auto.convert.join=false;

-- Q1: Who (with name) spends how much for food or appliances?
SELECT e.ename,
       SUM(CASE WHEN lower(x.`type`) = 'food'       THEN x.payment ELSE 0 END) AS food,
       SUM(CASE WHEN lower(x.`type`) = 'appliances' THEN x.payment ELSE 0 END) AS appliances,
       SUM(x.payment)                                                         AS food_and_appliances
FROM expense x
JOIN emp e ON x.empno = e.empno
WHERE lower(x.`type`) IN ('food', 'appliances')
GROUP BY e.ename
ORDER BY food_and_appliances DESC;

-- Q2: Which department made the most purchases?
-- "Most purchases" is ambiguous: number of transactions, number of items, or money spent.
-- All three are shown; the ranking is by number of transactions.
SELECT d.dname,
       COUNT(*)       AS purchases,
       SUM(x.`count`) AS items,
       SUM(x.payment) AS total_spent
FROM expense x
JOIN emp  e ON x.empno  = e.empno
JOIN dept d ON e.deptno = d.deptno
GROUP BY d.dname
ORDER BY purchases DESC;

-- Q3: Who spent the most?
SELECT e.ename,
       SUM(x.payment) AS total_spent
FROM expense x
JOIN emp e ON x.empno = e.empno
GROUP BY e.ename
ORDER BY total_spent DESC
LIMIT 1;