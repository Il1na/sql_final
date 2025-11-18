

WITH RECURSIVE cal AS (
  SELECT DATE('2015-06-01') AS m
  UNION ALL
  SELECT DATE_ADD(m, INTERVAL 1 MONTH) FROM cal
  WHERE m < DATE('2016-05-01')
),
cust_m AS (
  SELECT ID_client, DATE_FORMAT(date_new,'%Y-%m-01') AS m
  FROM transactions_f
  WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
  GROUP BY ID_client, DATE_FORMAT(date_new,'%Y-%m-01')
)
SELECT cm.ID_client
FROM cal
JOIN cust_m cm ON cm.m = cal.m
GROUP BY cm.ID_client
HAVING COUNT(*) = 12;

##############################################################################

SELECT ROUND(AVG(Sum_payment), 2) AS avg_check
FROM transactions_f
WHERE date_new >= @from AND date_new < @to;

#################################################################################


WITH msum AS (
  SELECT DATE_FORMAT(date_new,'%Y-%m-01') AS m, SUM(Sum_payment) s
  FROM transactions_f
  WHERE date_new >= @from AND date_new < @to
  GROUP BY DATE_FORMAT(date_new,'%Y-%m-01')
)
SELECT ROUND(AVG(s),2) AS avg_sum_per_month
FROM msum;

############################################################################

SELECT ID_client, COUNT(*) AS ops_cnt
FROM transactions_f
WHERE date_new >= @from AND date_new < @to
GROUP BY ID_client
ORDER BY ops_cnt DESC;

###########################################################################




SELECT
  DATE_FORMAT(date_new, '%Y-%m-01')           AS month_,
  ROUND(AVG(Sum_payment), 2)                  AS avg_check_in_month,
  COUNT(*)                                    AS ops_in_month,
  COUNT(DISTINCT ID_client)                   AS clients_in_month,
  ROUND(100 * COUNT(*) / (
    SELECT COUNT(*) FROM transactions_f
    WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
  ), 2)                                       AS pct_ops_of_year,
  ROUND(100 * SUM(Sum_payment) / (
    SELECT SUM(Sum_payment) FROM transactions_f
    WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
  ), 2)                                       AS pct_amount_of_year
FROM transactions_f
WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
GROUP BY month_
ORDER BY month_;

############################################

SELECT
  DATE_FORMAT(t.date_new, '%Y-%m') AS month_,
  COALESCE(NULLIF(c.Gender,''),'NA') AS gender,
  COUNT(*) AS ops_cnt,
  ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY DATE_FORMAT(t.date_new,'%Y-%m')),2) AS pct_ops,
  SUM(t.Sum_payment) AS sum_amt,
  ROUND(100 * SUM(t.Sum_payment) / SUM(SUM(t.Sum_payment)) OVER (PARTITION BY DATE_FORMAT(t.date_new,'%Y-%m')),2) AS pct_sum
FROM transactions_f t
LEFT JOIN customers c ON c.Id_client = t.ID_client
WHERE t.date_new >= '2015-06-01' AND t.date_new < '2016-06-01'
GROUP BY month_, gender
ORDER BY month_, gender;
############################################################################


SELECT
  CASE
    WHEN c.Age IS NULL OR c.Age='' THEN 'unknown'
    ELSE CONCAT(FLOOR(c.Age/10)*10, '-', FLOOR(c.Age/10)*10+9)
  END AS age_band,
  COUNT(*) AS ops_all,
  SUM(t.Sum_payment) AS sum_all
FROM transactions_f t
LEFT JOIN customers c ON c.Id_client = t.ID_client
WHERE t.date_new >= '2015-06-01' AND t.date_new < '2016-06-01'
GROUP BY age_band
ORDER BY age_band;


#################################################




















