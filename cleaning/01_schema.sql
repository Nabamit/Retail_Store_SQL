-- =====================================================================
-- 01_schema.sql : create the project database and load the raw CSV files
-- Database      : retail_store_analytics (MySQL 8.0)
-- Run from the repository root, with LOCAL INFILE enabled:
--   mysql --local-infile=1 -u <user> -p < cleaning/01_schema.sql
-- =====================================================================

CREATE DATABASE IF NOT EXISTS retail_store_analytics
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE retail_store_analytics;

-- ---------------------------------------------------------------------
-- 1. Staging tables. Every column is text, so no row can fail on load
--    and the raw values stay available for investigation.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS stg_customer;
CREATE TABLE stg_customer (
  customer_id VARCHAR(20),
  dob         VARCHAR(20),
  gender      VARCHAR(10),
  city_code   VARCHAR(10)
);

DROP TABLE IF EXISTS stg_transactions;
CREATE TABLE stg_transactions (
  transaction_id   VARCHAR(20),
  cust_id          VARCHAR(20),
  tran_date        VARCHAR(20),
  prod_subcat_code VARCHAR(10),
  prod_cat_code    VARCHAR(10),
  qty              VARCHAR(10),
  rate             VARCHAR(20),
  tax              VARCHAR(20),
  total_amt        VARCHAR(20),
  store_type       VARCHAR(30)
);

DROP TABLE IF EXISTS stg_prod_cat_info;
CREATE TABLE stg_prod_cat_info (
  prod_cat_code     VARCHAR(10),
  prod_cat          VARCHAR(50),
  prod_sub_cat_code VARCHAR(10),
  prod_subcat       VARCHAR(50)
);

-- ---------------------------------------------------------------------
-- 2. Load the files. The last column drops a trailing carriage return,
--    so files with Windows (CRLF) or Unix (LF) line ends both load.
-- ---------------------------------------------------------------------
LOAD DATA LOCAL INFILE 'data/Customer.csv'
INTO TABLE stg_customer
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(customer_id, dob, gender, @city_code)
SET city_code = TRIM(TRAILING '\r' FROM @city_code);

LOAD DATA LOCAL INFILE 'data/Transactions.csv'
INTO TABLE stg_transactions
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(transaction_id, cust_id, tran_date, prod_subcat_code, prod_cat_code,
 qty, rate, tax, total_amt, @store_type)
SET store_type = TRIM(TRAILING '\r' FROM @store_type);

LOAD DATA LOCAL INFILE 'data/prod_cat_info.csv'
INTO TABLE stg_prod_cat_info
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(prod_cat_code, prod_cat, prod_sub_cat_code, @prod_subcat)
SET prod_subcat = TRIM(TRAILING '\r' FROM @prod_subcat);

-- ---------------------------------------------------------------------
-- 3. Load check. Expected: 5647, 23053 and 23 rows.
-- ---------------------------------------------------------------------
SELECT 'stg_customer' AS table_name, COUNT(*) AS rows_loaded FROM stg_customer
UNION ALL SELECT 'stg_transactions',  COUNT(*) FROM stg_transactions
UNION ALL SELECT 'stg_prod_cat_info', COUNT(*) FROM stg_prod_cat_info;
