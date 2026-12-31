-- =====================================================================
-- 04_analysis.sql : answers to the 26 business questions
-- Database        : retail_store_analytics (MySQL 8.0)
-- Tables          : customer, transactions, prod_cat_info
-- Definitions used in every query
--   sale row      : is_return = 0        return row : is_return = 1
--   gross sales   : total_amt of sale rows, tax included
--   returns       : total_amt of return rows (negative in the data)
--   net revenue   : gross sales + returns = SUM(total_amt)
--   "today"       : the last date in the data, 28 Feb 2014
-- =====================================================================
USE retail_store_analytics;

-- ============ SECTION A. DATA PREPARATION QUESTIONS ==================

-- Q1. How many rows are in each table, and how many are return transactions?
SELECT 'customer' AS table_name, COUNT(*) AS total_rows, NULL AS return_rows FROM customer
UNION ALL
SELECT 'prod_cat_info', COUNT(*), NULL FROM prod_cat_info
UNION ALL
SELECT 'transactions', COUNT(*), SUM(is_return) FROM transactions;

-- Q2. What time range does the data cover, in days, months and years?
SELECT MIN(tran_date) AS first_date,
       MAX(tran_date) AS last_date,
       DATEDIFF(MAX(tran_date), MIN(tran_date)) + 1 AS days_covered,
       TIMESTAMPDIFF(MONTH, MIN(tran_date), MAX(tran_date)) AS full_months,
       TIMESTAMPDIFF(YEAR, MIN(tran_date), MAX(tran_date)) AS full_years
FROM transactions;

-- Q3. Which category does the subcategory "DIY" belong to?
SELECT prod_cat, prod_subcat
FROM prod_cat_info
WHERE prod_subcat = 'DIY';

-- ============ SECTION B. BUSINESS QUESTIONS ==========================

-- Q4. Which channel (store type) is used most often?
SELECT store_type,
       SUM(NOT is_return) AS sales_count,
       SUM(is_return) AS return_count,
       COUNT(*) AS all_transactions,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_transactions
FROM transactions
GROUP BY store_type
ORDER BY all_transactions DESC;

-- Q5a. How many male and female customers are there?
SELECT COALESCE(gender, 'Unknown') AS gender,
       COUNT(*) AS customers,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_customers
FROM customer
GROUP BY customer.gender
ORDER BY customers DESC;

-- Q5b. Which city has the most customers?
SELECT COALESCE(city_code, 'Unknown') AS city_code,
       COUNT(*) AS customers,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_customers
FROM customer
GROUP BY customer.city_code
ORDER BY customers DESC;

-- Q6a. Which subcategories are under Books?
SELECT prod_sub_cat_code, prod_subcat
FROM prod_cat_info
WHERE prod_cat = 'Books'
ORDER BY prod_sub_cat_code;

-- Q6b. What is the largest quantity ever ordered in one transaction?
SELECT MAX(qty) AS max_quantity,
       SUM(qty = 5) AS sales_with_quantity_5
FROM transactions
WHERE is_return = 0;

-- Q7. What is the net revenue from Electronics and Books?
SELECT COALESCE(p.prod_cat, 'Both categories') AS prod_cat,
       ROUND(SUM(t.total_amt), 2) AS net_revenue
FROM transactions t
JOIN prod_cat_info p
  ON p.prod_cat_code = t.prod_cat_code AND p.prod_sub_cat_code = t.prod_subcat_code
WHERE p.prod_cat IN ('Electronics', 'Books')
GROUP BY p.prod_cat WITH ROLLUP;

-- Q8. Which customers have more than 10 transactions, not counting returns?
SELECT cust_id,
       COUNT(*) AS purchases,
       ROUND(SUM(total_amt), 2) AS gross_spend
FROM transactions
WHERE is_return = 0
GROUP BY cust_id
HAVING COUNT(*) > 10
ORDER BY purchases DESC, gross_spend DESC;

-- Q9. What is the revenue from Electronics and Clothing at Flagship stores?
SELECT COALESCE(p.prod_cat, 'Both categories') AS prod_cat,
       ROUND(SUM(t.total_amt), 2) AS net_revenue
FROM transactions t
JOIN prod_cat_info p
  ON p.prod_cat_code = t.prod_cat_code AND p.prod_sub_cat_code = t.prod_subcat_code
WHERE p.prod_cat IN ('Electronics', 'Clothing')
  AND t.store_type = 'Flagship store'
GROUP BY p.prod_cat WITH ROLLUP;

-- Q10. How much do male customers spend on Electronics, by subcategory?
SELECT COALESCE(p.prod_subcat, 'All Electronics') AS prod_subcat,
       ROUND(SUM(t.total_amt), 2) AS net_revenue
FROM transactions t
JOIN customer c ON c.customer_id = t.cust_id
JOIN prod_cat_info p
  ON p.prod_cat_code = t.prod_cat_code AND p.prod_sub_cat_code = t.prod_subcat_code
WHERE c.gender = 'M' AND p.prod_cat = 'Electronics'
GROUP BY p.prod_subcat WITH ROLLUP;

-- Q11. What share of sales and of returns comes from each of the top 5 subcategories by sales?
WITH subcat AS (
  SELECT p.prod_cat, p.prod_subcat,
         SUM(CASE WHEN t.is_return = 0 THEN t.total_amt ELSE 0 END) AS sales,
         SUM(CASE WHEN t.is_return = 1 THEN -t.total_amt ELSE 0 END) AS returned
  FROM transactions t
  JOIN prod_cat_info p
    ON p.prod_cat_code = t.prod_cat_code AND p.prod_sub_cat_code = t.prod_subcat_code
  GROUP BY p.prod_cat, p.prod_subcat
), shares AS (
  SELECT prod_cat, prod_subcat, sales, returned,
         100 * sales / SUM(sales) OVER () AS pct_sales,
         100 * returned / SUM(returned) OVER () AS pct_returns
  FROM subcat
)
SELECT prod_cat, prod_subcat, ROUND(sales, 2) AS gross_sales,
       ROUND(pct_sales, 2) AS pct_of_sales,
       ROUND(pct_returns, 2) AS pct_of_returns
FROM shares
ORDER BY sales DESC
LIMIT 5;

-- Q12. What is the net revenue from customers aged 25 to 35 in the last 30 days of data?
WITH last_day AS (SELECT MAX(tran_date) AS today FROM transactions)
SELECT MIN(t.tran_date) AS from_date,
       MAX(t.tran_date) AS to_date,
       COUNT(DISTINCT t.cust_id) AS customers,
       ROUND(SUM(t.total_amt), 2) AS net_revenue
FROM transactions t
JOIN customer c ON c.customer_id = t.cust_id
CROSS JOIN last_day d
WHERE t.tran_date > d.today - INTERVAL 30 DAY
  AND TIMESTAMPDIFF(YEAR, c.dob, d.today) BETWEEN 25 AND 35;

-- Q13. Which category has the highest value of returns in the last 3 months of data?
WITH last_day AS (SELECT MAX(tran_date) AS today FROM transactions)
SELECT p.prod_cat,
       COUNT(*) AS return_rows,
       ROUND(SUM(-t.total_amt), 2) AS returned_value
FROM transactions t
JOIN prod_cat_info p
  ON p.prod_cat_code = t.prod_cat_code AND p.prod_sub_cat_code = t.prod_subcat_code
CROSS JOIN last_day d
WHERE t.is_return = 1
  AND t.tran_date > d.today - INTERVAL 3 MONTH
GROUP BY p.prod_cat
ORDER BY returned_value DESC;

-- Q14. Which store type sells the most by value and by quantity?
SELECT store_type,
       ROUND(SUM(CASE WHEN is_return = 0 THEN total_amt END), 2) AS gross_sales,
       SUM(CASE WHEN is_return = 0 THEN qty END) AS quantity_sold,
       ROUND(SUM(total_amt), 2) AS net_revenue,
       SUM(qty) AS net_quantity
FROM transactions
GROUP BY store_type
ORDER BY gross_sales DESC;

-- Q15. Which categories have an average revenue per transaction above the overall average?
SELECT p.prod_cat,
       ROUND(AVG(t.total_amt), 2) AS avg_revenue,
       (SELECT ROUND(AVG(total_amt), 2) FROM transactions) AS overall_avg
FROM transactions t
JOIN prod_cat_info p
  ON p.prod_cat_code = t.prod_cat_code AND p.prod_sub_cat_code = t.prod_subcat_code
GROUP BY p.prod_cat
HAVING AVG(t.total_amt) > (SELECT AVG(total_amt) FROM transactions)
ORDER BY avg_revenue DESC;

-- Q16. What is the average and total revenue by subcategory for the top 5 categories by quantity sold?
WITH top_categories AS (
  SELECT prod_cat_code, SUM(qty) AS category_qty
  FROM transactions
  WHERE is_return = 0
  GROUP BY prod_cat_code
  ORDER BY category_qty DESC
  LIMIT 5
)
SELECT p.prod_cat, tc.category_qty, p.prod_subcat,
       ROUND(AVG(t.total_amt), 2) AS avg_revenue,
       ROUND(SUM(t.total_amt), 2) AS total_revenue
FROM transactions t
JOIN top_categories tc ON tc.prod_cat_code = t.prod_cat_code
JOIN prod_cat_info p
  ON p.prod_cat_code = t.prod_cat_code AND p.prod_sub_cat_code = t.prod_subcat_code
GROUP BY p.prod_cat, tc.category_qty, p.prod_subcat
ORDER BY tc.category_qty DESC, total_revenue DESC;

-- ============ SECTION C. KEY MANAGEMENT QUESTIONS ====================

-- Q17. What are gross sales, returns and net revenue, in total and by year?
WITH yearly AS (
  SELECT YEAR(tran_date) AS yr,
         CASE WHEN is_return = 0 THEN total_amt ELSE 0 END AS sale_amt,
         CASE WHEN is_return = 1 THEN total_amt ELSE 0 END AS return_amt
  FROM transactions
)
SELECT COALESCE(yr, 'Total') AS sales_year,
       ROUND(SUM(sale_amt), 2) AS gross_sales,
       ROUND(SUM(return_amt), 2) AS returns_value,
       ROUND(SUM(sale_amt + return_amt), 2) AS net_revenue,
       ROUND(-100 * SUM(return_amt) / SUM(sale_amt), 1) AS returns_pct_of_gross
FROM yearly
GROUP BY yr WITH ROLLUP;

-- Q18. How much net revenue does each category bring in through each channel?
SELECT COALESCE(p.prod_cat, 'All categories') AS prod_cat,
       ROUND(SUM(CASE WHEN t.store_type = 'e-Shop'         THEN t.total_amt ELSE 0 END), 0) AS e_shop,
       ROUND(SUM(CASE WHEN t.store_type = 'MBR'            THEN t.total_amt ELSE 0 END), 0) AS mbr,
       ROUND(SUM(CASE WHEN t.store_type = 'Flagship store' THEN t.total_amt ELSE 0 END), 0) AS flagship,
       ROUND(SUM(CASE WHEN t.store_type = 'TeleShop'       THEN t.total_amt ELSE 0 END), 0) AS teleshop,
       ROUND(SUM(t.total_amt), 0) AS net_revenue
FROM transactions t
JOIN prod_cat_info p
  ON p.prod_cat_code = t.prod_cat_code AND p.prod_sub_cat_code = t.prod_subcat_code
GROUP BY p.prod_cat WITH ROLLUP
ORDER BY GROUPING(p.prod_cat), net_revenue DESC;

-- Q19. Which age groups do the customers belong to, and how much does each group spend?
WITH last_day AS (SELECT MAX(tran_date) AS today FROM transactions),
customer_spend AS (
  SELECT c.customer_id,
         TIMESTAMPDIFF(YEAR, c.dob, d.today) AS age,
         COALESCE(SUM(t.total_amt), 0) AS net_spend
  FROM customer c
  CROSS JOIN last_day d
  LEFT JOIN transactions t ON t.cust_id = c.customer_id
  GROUP BY c.customer_id, c.dob, d.today
)
SELECT CASE WHEN age < 25 THEN 'Under 25'
            WHEN age <= 35 THEN '25-35'
            ELSE 'Over 35' END AS age_group,
       MIN(age) AS youngest, MAX(age) AS oldest,
       COUNT(*) AS customers,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_customers,
       ROUND(SUM(net_spend), 2) AS net_revenue,
       ROUND(AVG(net_spend), 2) AS net_spend_per_customer
FROM customer_spend
GROUP BY age_group
ORDER BY youngest;

-- Q20. Who are the 10 most valuable customers by net spend?
SELECT t.cust_id, COALESCE(c.gender, 'Unknown') AS gender, c.city_code,
       SUM(NOT t.is_return) AS purchases,
       SUM(t.is_return) AS return_rows,
       ROUND(SUM(t.total_amt), 2) AS net_spend
FROM transactions t
JOIN customer c ON c.customer_id = t.cust_id
GROUP BY t.cust_id, c.gender, c.city_code
ORDER BY net_spend DESC
LIMIT 10;

-- Q21. Which sales were refunded more than once, and what did the extra refunds cost?
WITH numbered_returns AS (
  SELECT transaction_id, total_amt,
         ROW_NUMBER() OVER (PARTITION BY transaction_id ORDER BY tran_date) AS return_no
  FROM transactions
  WHERE is_return = 1
)
SELECT COUNT(DISTINCT transaction_id) AS sales_refunded_again,
       COUNT(*) AS extra_refund_rows,
       ROUND(SUM(-total_amt), 2) AS extra_refund_value,
       ROUND(100 * SUM(total_amt)
             / (SELECT SUM(total_amt) FROM transactions WHERE is_return = 1), 1) AS pct_of_all_returns
FROM numbered_returns
WHERE return_no > 1;

-- ============ SECTION D. ADVANCED SQL ================================

-- Q22. Who are the top 3 customers by net spend in each city? (RANK)
WITH spend AS (
  SELECT c.city_code, c.customer_id, SUM(t.total_amt) AS net_spend
  FROM customer c
  JOIN transactions t ON t.cust_id = c.customer_id
  WHERE c.city_code IS NOT NULL
  GROUP BY c.city_code, c.customer_id
), ranked AS (
  SELECT city_code, customer_id, net_spend,
         RANK() OVER (PARTITION BY city_code ORDER BY net_spend DESC) AS city_rank
  FROM spend
)
SELECT city_code, city_rank, customer_id, ROUND(net_spend, 2) AS net_spend
FROM ranked
WHERE city_rank <= 3
ORDER BY city_code, city_rank;

-- Q23. How does net revenue change from month to month? (LAG)
WITH monthly AS (
  SELECT DATE_FORMAT(tran_date, '%Y-%m') AS sales_month, SUM(total_amt) AS net_revenue
  FROM transactions
  GROUP BY sales_month
)
SELECT sales_month,
       ROUND(net_revenue, 2) AS net_revenue,
       ROUND(net_revenue - LAG(net_revenue) OVER (ORDER BY sales_month), 2) AS change_amount,
       ROUND(100 * (net_revenue / LAG(net_revenue) OVER (ORDER BY sales_month) - 1), 1) AS change_pct
FROM monthly
ORDER BY sales_month;

-- Q24. Which RFM segments should marketing target? (NTILE)
-- Each score runs from 1 (worst) to 5 (best). customer_id breaks ties, so the result is repeatable.
WITH rfm AS (
  SELECT cust_id,
         DATEDIFF((SELECT MAX(tran_date) FROM transactions),
                  MAX(CASE WHEN is_return = 0 THEN tran_date END)) AS recency_days,
         SUM(NOT is_return) AS frequency,
         SUM(total_amt) AS monetary
  FROM transactions
  GROUP BY cust_id
  HAVING frequency > 0
), scored AS (
  SELECT cust_id, recency_days, frequency, monetary,
         NTILE(5) OVER (ORDER BY recency_days DESC, cust_id) AS r,
         NTILE(5) OVER (ORDER BY frequency, cust_id) AS f,
         NTILE(5) OVER (ORDER BY monetary, cust_id) AS m
  FROM rfm
), segmented AS (
  SELECT *,
         CASE WHEN r >= 4 AND f >= 4 AND m >= 4 THEN 'Champions'
              WHEN r >= 3 AND f >= 3            THEN 'Loyal'
              WHEN r >= 3                       THEN 'Recent, low frequency'
              WHEN f >= 3                       THEN 'At-risk'
              ELSE 'Lost' END AS segment
  FROM scored
)
SELECT segment,
       COUNT(*) AS customers,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_customers,
       ROUND(AVG(recency_days), 0) AS avg_recency_days,
       ROUND(AVG(frequency), 1) AS avg_purchases,
       ROUND(AVG(monetary), 2) AS avg_net_spend,
       ROUND(100 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS pct_of_net_revenue
FROM segmented
GROUP BY segment
ORDER BY avg_net_spend DESC;

-- Q25. Where are return rates highest, by category?
SELECT p.prod_cat,
       SUM(NOT t.is_return) AS sales_count,
       SUM(t.is_return) AS return_count,
       ROUND(100 * SUM(t.is_return) / SUM(NOT t.is_return), 1) AS return_rate_pct,
       ROUND(-100 * SUM(CASE WHEN t.is_return = 1 THEN t.total_amt ELSE 0 END)
             / SUM(CASE WHEN t.is_return = 0 THEN t.total_amt ELSE 0 END), 1) AS returned_value_pct
FROM transactions t
JOIN prod_cat_info p
  ON p.prod_cat_code = t.prod_cat_code AND p.prod_sub_cat_code = t.prod_subcat_code
GROUP BY p.prod_cat
ORDER BY return_rate_pct DESC;

-- Q26. Do customers come back? Cohorts by first purchase quarter
-- Each column is the share of the cohort that bought again N quarters after the first one.
-- NULL means that quarter is outside the data. 2014 Q1 is incomplete, so it is left out.
WITH purchases AS (
  SELECT DISTINCT cust_id, YEAR(tran_date) * 4 + QUARTER(tran_date) - 1 AS qtr
  FROM transactions
  WHERE is_return = 0 AND tran_date < '2014-01-01'
), first_purchases AS (
  SELECT cust_id, qtr, MIN(qtr) OVER (PARTITION BY cust_id) AS first_qtr
  FROM purchases
), cohorts AS (
  SELECT cust_id, first_qtr,
         qtr - first_qtr AS n,                     -- quarters since the first purchase
         2013 * 4 + 3 - first_qtr AS last_n        -- quarters of data after the first one
  FROM first_purchases
)
SELECT CONCAT(first_qtr DIV 4, ' Q', first_qtr MOD 4 + 1) AS first_purchase,
       COUNT(DISTINCT cust_id) AS customers,
       ROUND(COUNT(*) / COUNT(DISTINCT cust_id), 1) AS avg_active_quarters,
       IF(last_n >= 1, ROUND(100 * SUM(n = 1) / COUNT(DISTINCT cust_id), 1), NULL) AS q1_pct,
       IF(last_n >= 2, ROUND(100 * SUM(n = 2) / COUNT(DISTINCT cust_id), 1), NULL) AS q2_pct,
       IF(last_n >= 4, ROUND(100 * SUM(n = 4) / COUNT(DISTINCT cust_id), 1), NULL) AS q4_pct,
       IF(last_n >= 8, ROUND(100 * SUM(n = 8) / COUNT(DISTINCT cust_id), 1), NULL) AS q8_pct
FROM cohorts
GROUP BY first_qtr, last_n
ORDER BY first_qtr;
