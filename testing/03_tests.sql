-- =====================================================================
-- 03_tests.sql : check the clean data and the analysis numbers
-- Database     : retail_store_analytics (MySQL 8.0)
-- Every test writes one row to test_results: expected value, actual value
-- and PASS or FAIL. The last queries show all results and a summary.
-- =====================================================================
USE retail_store_analytics;

DROP TABLE IF EXISTS test_results;
CREATE TABLE test_results (
  test_no   INT PRIMARY KEY,
  test_area VARCHAR(20)   NOT NULL,
  test_name VARCHAR(120)  NOT NULL,
  expected  DECIMAL(18,3) NOT NULL,
  actual    DECIMAL(18,3) NULL,
  status    VARCHAR(4) AS (IF(actual <=> expected, 'PASS', 'FAIL')) STORED
);

-- ============ A. ROW COUNTS AND CLEANING =============================

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 1, 'Row count', 'Raw transactions loaded', 23053, COUNT(*) FROM stg_transactions;

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 2, 'Row count', 'Clean transactions after removing 13 duplicates', 23040, COUNT(*) FROM transactions;

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 3, 'Row count', 'Clean customers', 5647, COUNT(*) FROM customer;

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 4, 'Row count', 'Clean product rows', 23, COUNT(*) FROM prod_cat_info;

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 5, 'Cleaning', 'Exact duplicate transactions left', 0, COUNT(*)
FROM (
  SELECT 1 FROM transactions
  GROUP BY transaction_id, cust_id, tran_date, prod_subcat_code, prod_cat_code,
           qty, rate, tax, total_amt, store_type
  HAVING COUNT(*) > 1
) d;

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 6, 'Cleaning', 'Dates outside 25 Jan 2011 to 28 Feb 2014', 0, COUNT(*)
FROM transactions
WHERE tran_date NOT BETWEEN '2011-01-25' AND '2014-02-28';

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 7, 'Cleaning', 'Customers with unknown gender', 2, COUNT(*) FROM customer WHERE gender IS NULL;

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 8, 'Cleaning', 'Customers with unknown city', 2, COUNT(*) FROM customer WHERE city_code IS NULL;

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 9, 'Cleaning', 'Return flag that does not match the quantity sign', 0, COUNT(*)
FROM transactions
WHERE is_return <> (qty < 0);

-- Raw total without duplicates must equal the clean total
INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 10, 'Cleaning', 'Clean net total equals raw net total without duplicates',
       (SELECT SUM(CAST(total_amt AS DECIMAL(12,3))) FROM (SELECT DISTINCT * FROM stg_transactions) r),
       (SELECT SUM(total_amt) FROM transactions);

-- ============ B. RELATIONSHIPS =======================================

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 11, 'Relationship', 'Transactions without a customer', 0, COUNT(*)
FROM transactions t
LEFT JOIN customer c ON c.customer_id = t.cust_id
WHERE c.customer_id IS NULL;

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 12, 'Relationship', 'Transactions without a product', 0, COUNT(*)
FROM transactions t
LEFT JOIN prod_cat_info p
  ON p.prod_cat_code = t.prod_cat_code AND p.prod_sub_cat_code = t.prod_subcat_code
WHERE p.prod_cat_code IS NULL;

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 13, 'Relationship', 'Two-column product join keeps every row', 23040, COUNT(*)
FROM transactions t
JOIN prod_cat_info p
  ON p.prod_cat_code = t.prod_cat_code AND p.prod_sub_cat_code = t.prod_subcat_code;

-- Known data issue: these 2 returns have no sale in the data
INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 14, 'Relationship', 'Returns without a matching sale (known issue)', 2, COUNT(*)
FROM transactions r
LEFT JOIN transactions s ON s.transaction_id = r.transaction_id AND s.is_return = 0
WHERE r.is_return = 1 AND s.tran_key IS NULL;

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 15, 'Relationship', 'Returns dated before their sale', 0, COUNT(*)
FROM transactions r
JOIN transactions s ON s.transaction_id = r.transaction_id AND s.is_return = 0
WHERE r.is_return = 1 AND r.tran_date < s.tran_date;

-- Known data issue: the same sale is refunded in full two or three times
INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 16, 'Relationship', 'Sales refunded more than once (known issue)', 104, COUNT(*)
FROM (
  SELECT transaction_id FROM transactions
  WHERE is_return = 1
  GROUP BY transaction_id
  HAVING COUNT(*) > 1
) x;

-- ============ C. AMOUNTS =============================================

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 17, 'Amount', 'Rows where tax is not 10.5% of qty x rate', 0, COUNT(*)
FROM transactions
WHERE ABS(tax - 0.105 * qty * rate) > 0.01;

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 18, 'Amount', 'Rows where total is not qty x rate plus tax', 0, COUNT(*)
FROM transactions
WHERE ABS(ABS(total_amt) - (ABS(qty * rate) + tax)) > 0.01;

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 19, 'Amount', 'Returns with a positive total, or sales with a negative one', 0, COUNT(*)
FROM transactions
WHERE is_return <> (total_amt < 0);

-- ============ D. ANALYSIS RECONCILIATION =============================

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 20, 'Reconciliation', 'Net revenue equals gross sales plus returns',
       SUM(total_amt),
       SUM(CASE WHEN is_return = 0 THEN total_amt END) + SUM(CASE WHEN is_return = 1 THEN total_amt END)
FROM transactions;

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 21, 'Reconciliation', 'Net revenue by category adds up to the total',
       (SELECT SUM(total_amt) FROM transactions), SUM(x.net)
FROM (
  SELECT p.prod_cat, SUM(t.total_amt) AS net
  FROM transactions t
  JOIN prod_cat_info p
    ON p.prod_cat_code = t.prod_cat_code AND p.prod_sub_cat_code = t.prod_subcat_code
  GROUP BY p.prod_cat
) x;

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 22, 'Reconciliation', 'Net spend by customer adds up to the total',
       (SELECT SUM(total_amt) FROM transactions), SUM(x.net)
FROM (
  SELECT c.customer_id, SUM(t.total_amt) AS net
  FROM customer c JOIN transactions t ON t.cust_id = c.customer_id
  GROUP BY c.customer_id
) x;

INSERT INTO test_results (test_no, test_area, test_name, expected, actual)
SELECT 23, 'Reconciliation', 'Cohort sizes to 2013 add up to all buyers to 2013',
       (SELECT COUNT(DISTINCT cust_id) FROM transactions
        WHERE is_return = 0 AND tran_date < '2014-01-01'),
       SUM(x.cohort_size)
FROM (
  SELECT first_date_qtr, COUNT(*) AS cohort_size
  FROM (
    SELECT cust_id, CONCAT(YEAR(MIN(tran_date)), QUARTER(MIN(tran_date))) AS first_date_qtr
    FROM transactions
    WHERE is_return = 0 AND tran_date < '2014-01-01'
    GROUP BY cust_id
  ) f
  GROUP BY first_date_qtr
) x;

-- T1. All test results
SELECT test_no, test_area, test_name, expected, actual, status
FROM test_results
ORDER BY test_no;

-- T2. Summary
SELECT COUNT(*) AS tests, SUM(status = 'PASS') AS passed, SUM(status = 'FAIL') AS failed
FROM test_results;

-- ============ E. STATISTICAL TESTS ===================================

-- T3. Chi-square test. H0: the category mix is the same in every store type.
--     Degrees of freedom = (4 - 1) x (6 - 1) = 15, critical value at 5% = 24.996
WITH observed AS (
  SELECT store_type, prod_cat_code, COUNT(*) AS o
  FROM transactions
  GROUP BY store_type, prod_cat_code
), expected_counts AS (
  SELECT o,
         SUM(o) OVER (PARTITION BY store_type) * SUM(o) OVER (PARTITION BY prod_cat_code)
           / SUM(o) OVER () AS e
  FROM observed
)
SELECT ROUND(SUM(POW(o - e, 2) / e), 3) AS chi_square,
       15 AS degrees_of_freedom,
       24.996 AS critical_value_5pct,
       IF(SUM(POW(o - e, 2) / e) > 24.996, 'Reject H0', 'Fail to reject H0') AS decision
FROM expected_counts;

-- T4. Welch t-test. H0: men and women spend the same on average per purchase (sales only).
--     The samples are large, so the two-sided critical value at 5% is 1.960
WITH s AS (
  SELECT c.gender, COUNT(*) AS n, AVG(t.total_amt) AS mean_amt, VAR_SAMP(t.total_amt) AS var_amt
  FROM transactions t
  JOIN customer c ON c.customer_id = t.cust_id
  WHERE t.is_return = 0 AND c.gender IS NOT NULL
  GROUP BY c.gender
)
SELECT m.n AS male_sales, ROUND(m.mean_amt, 2) AS male_mean,
       f.n AS female_sales, ROUND(f.mean_amt, 2) AS female_mean,
       ROUND((m.mean_amt - f.mean_amt) / SQRT(m.var_amt / m.n + f.var_amt / f.n), 3) AS t_statistic,
       1.960 AS critical_value_5pct,
       IF(ABS((m.mean_amt - f.mean_amt) / SQRT(m.var_amt / m.n + f.var_amt / f.n)) > 1.960,
          'Reject H0', 'Fail to reject H0') AS decision
FROM s m
JOIN s f ON m.gender = 'M' AND f.gender = 'F';
