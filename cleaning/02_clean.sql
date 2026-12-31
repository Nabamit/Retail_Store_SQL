-- =====================================================================
-- 02_clean.sql : investigate the raw data, then build the clean tables
-- Database     : retail_store_analytics (MySQL 8.0)
-- Part A only reads the staging tables. Part B creates the clean tables:
--   customer, prod_cat_info, transactions
-- =====================================================================
USE retail_store_analytics;

-- #####################################################################
-- PART A. INVESTIGATION
-- #####################################################################

-- A1. Missing values in each column of each table
SELECT 'customer' AS table_name,
       SUM(customer_id = '') AS id_blank, SUM(dob = '') AS dob_blank,
       SUM(gender = '') AS gender_blank, SUM(city_code = '') AS city_blank
FROM stg_customer;

SELECT SUM(transaction_id = '' OR cust_id = '' OR tran_date = ''
        OR prod_subcat_code = '' OR prod_cat_code = '' OR qty = ''
        OR rate = '' OR tax = '' OR total_amt = '' OR store_type = '') AS transaction_rows_with_blank
FROM stg_transactions;

SELECT SUM(prod_cat_code = '' OR prod_cat = ''
        OR prod_sub_cat_code = '' OR prod_subcat = '') AS product_rows_with_blank
FROM stg_prod_cat_info;

-- A2. Customers with a missing gender or city
SELECT * FROM stg_customer WHERE gender = '' OR city_code = '';

-- A3. Date formats in the transactions
SELECT CASE WHEN tran_date REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'     THEN 'dd-mm-yyyy'
            WHEN tran_date REGEXP '^[0-9]{1,2}/[0-9]{1,2}/[0-9]{4}$' THEN 'd/m/yyyy'
            ELSE 'other' END AS date_format,
       COUNT(*) AS row_count,
       MAX(CAST(SUBSTRING_INDEX(REPLACE(tran_date, '/', '-'), '-', 1) AS UNSIGNED)) AS max_first_part,
       MAX(CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(REPLACE(tran_date, '/', '-'), '-', 2), '-', -1) AS UNSIGNED)) AS max_second_part
FROM stg_transactions
GROUP BY date_format;

-- A4. Is d/m/yyyy really day-first? Read the slash dates both ways and
--     count returns that would come before their own sale.
WITH parsed AS (
  SELECT transaction_id, CAST(qty AS SIGNED) AS qty,
         STR_TO_DATE(REPLACE(tran_date, '/', '-'), '%d-%m-%Y') AS day_first,
         CASE WHEN tran_date LIKE '%/%' THEN STR_TO_DATE(tran_date, '%m/%d/%Y')
              ELSE STR_TO_DATE(tran_date, '%d-%m-%Y') END AS month_first
  FROM stg_transactions
)
SELECT SUM(r.day_first   < s.day_first)   AS returns_before_sale_if_day_first,
       SUM(r.month_first < s.month_first) AS returns_before_sale_if_month_first
FROM parsed r
JOIN parsed s ON s.transaction_id = r.transaction_id AND s.qty > 0
WHERE r.qty < 0;

-- A5. Exact duplicate rows, and whether they are sales or returns
SELECT COUNT(*) AS duplicated_groups, SUM(copies - 1) AS extra_rows,
       SUM(IF(CAST(qty AS SIGNED) < 0, copies - 1, 0)) AS extra_rows_that_are_returns
FROM (
  SELECT qty, COUNT(*) AS copies
  FROM stg_transactions
  GROUP BY transaction_id, cust_id, tran_date, prod_subcat_code, prod_cat_code,
           qty, rate, tax, total_amt, store_type
  HAVING COUNT(*) > 1
) d;

-- A6. Sign pattern: sales are positive, returns have negative qty, rate and total
SELECT SIGN(CAST(qty AS SIGNED)) AS qty_sign, SIGN(CAST(rate AS SIGNED)) AS rate_sign,
       SIGN(CAST(tax AS DECIMAL(10,3))) AS tax_sign,
       SIGN(CAST(total_amt AS DECIMAL(10,3))) AS total_sign, COUNT(*) AS row_count
FROM stg_transactions
GROUP BY qty_sign, rate_sign, tax_sign, total_sign;

-- A7. How many sale rows and return rows share one transaction_id (duplicates removed)
SELECT sale_rows, return_rows, COUNT(*) AS transaction_ids
FROM (
  SELECT transaction_id, SUM(CAST(qty AS SIGNED) > 0) AS sale_rows,
         SUM(CAST(qty AS SIGNED) < 0) AS return_rows
  FROM (SELECT DISTINCT * FROM stg_transactions) u
  GROUP BY transaction_id
) x
GROUP BY sale_rows, return_rows
ORDER BY transaction_ids DESC;

-- A8. Category values: spelling, spaces and unexpected codes
SELECT store_type, COUNT(*) AS row_count FROM stg_transactions GROUP BY store_type ORDER BY row_count DESC;
SELECT gender, COUNT(*) AS row_count FROM stg_customer GROUP BY gender ORDER BY row_count DESC;
SELECT SUM(store_type <> TRIM(store_type)) AS store_types_with_spaces FROM stg_transactions;

-- A9. Keys: is customer_id unique, and is the product key unique?
SELECT COUNT(*) AS customer_rows, COUNT(DISTINCT customer_id) AS unique_customers FROM stg_customer;
SELECT COUNT(*) AS product_rows, COUNT(DISTINCT prod_sub_cat_code) AS unique_subcat_codes,
       COUNT(DISTINCT prod_cat_code, prod_sub_cat_code) AS unique_code_pairs
FROM stg_prod_cat_info;

-- A10. Product join on one column against both columns
SELECT (SELECT COUNT(*) FROM stg_transactions) AS transaction_rows,
       (SELECT COUNT(*) FROM stg_transactions t JOIN stg_prod_cat_info p
          ON p.prod_cat_code = t.prod_cat_code
         AND p.prod_sub_cat_code = t.prod_subcat_code) AS two_column_join,
       (SELECT COUNT(*) FROM stg_transactions t JOIN stg_prod_cat_info p
          ON p.prod_sub_cat_code = t.prod_subcat_code) AS subcat_only_join;

-- #####################################################################
-- PART B. CLEANING
-- #####################################################################

-- Drop the child table first because of its foreign keys
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS customer;
DROP TABLE IF EXISTS prod_cat_info;

-- B1. customer: text dates become DATE, blank gender and city become NULL
CREATE TABLE customer (
  customer_id INT     NOT NULL PRIMARY KEY,
  dob         DATE    NOT NULL,
  gender      CHAR(1) NULL,
  city_code   TINYINT NULL,
  CONSTRAINT chk_gender CHECK (gender IN ('M', 'F')),
  CONSTRAINT chk_city   CHECK (city_code BETWEEN 1 AND 10)
);

INSERT INTO customer (customer_id, dob, gender, city_code)
SELECT CAST(customer_id AS UNSIGNED),
       STR_TO_DATE(dob, '%d-%m-%Y'),
       NULLIF(TRIM(gender), ''),
       NULLIF(TRIM(city_code), '')
FROM stg_customer;

-- B2. prod_cat_info: the key needs both codes, a subcategory code alone repeats
CREATE TABLE prod_cat_info (
  prod_cat_code     TINYINT     NOT NULL,
  prod_cat          VARCHAR(50) NOT NULL,
  prod_sub_cat_code TINYINT     NOT NULL,
  prod_subcat       VARCHAR(50) NOT NULL,
  PRIMARY KEY (prod_cat_code, prod_sub_cat_code)
);

INSERT INTO prod_cat_info (prod_cat_code, prod_cat, prod_sub_cat_code, prod_subcat)
SELECT CAST(prod_cat_code AS UNSIGNED), TRIM(prod_cat),
       CAST(prod_sub_cat_code AS UNSIGNED), TRIM(prod_subcat)
FROM stg_prod_cat_info;

-- B3. transactions: one date type, numeric types, a return flag and keys.
--     transaction_id repeats (a return reuses the id of its sale), so the
--     primary key is a new column, tran_key.
--     Amounts keep 3 decimals because the source has up to 3.
CREATE TABLE transactions (
  tran_key         INT           NOT NULL AUTO_INCREMENT PRIMARY KEY,
  transaction_id   BIGINT        NOT NULL,
  cust_id          INT           NOT NULL,
  tran_date        DATE          NOT NULL,
  prod_subcat_code TINYINT       NOT NULL,
  prod_cat_code    TINYINT       NOT NULL,
  qty              SMALLINT      NOT NULL,
  rate             DECIMAL(10,2) NOT NULL,
  tax              DECIMAL(10,3) NOT NULL,
  total_amt        DECIMAL(12,3) NOT NULL,
  store_type       VARCHAR(30)   NOT NULL,
  is_return        BOOLEAN       NOT NULL,
  CONSTRAINT chk_qty CHECK (qty <> 0),
  CONSTRAINT fk_tran_customer FOREIGN KEY (cust_id) REFERENCES customer (customer_id),
  CONSTRAINT fk_tran_product  FOREIGN KEY (prod_cat_code, prod_subcat_code)
             REFERENCES prod_cat_info (prod_cat_code, prod_sub_cat_code),
  INDEX idx_transaction_id (transaction_id),
  INDEX idx_tran_date (tran_date)
);

-- SELECT DISTINCT removes the 13 exact duplicate rows
INSERT INTO transactions (transaction_id, cust_id, tran_date, prod_subcat_code, prod_cat_code,
                          qty, rate, tax, total_amt, store_type, is_return)
SELECT DISTINCT
       CAST(transaction_id AS UNSIGNED),
       CAST(cust_id AS UNSIGNED),
       STR_TO_DATE(REPLACE(tran_date, '/', '-'), '%d-%m-%Y') AS clean_date,
       CAST(prod_subcat_code AS UNSIGNED),
       CAST(prod_cat_code AS UNSIGNED),
       CAST(qty AS SIGNED),
       CAST(rate AS DECIMAL(10,2)),
       CAST(tax AS DECIMAL(10,3)),
       CAST(total_amt AS DECIMAL(12,3)),
       TRIM(store_type),
       CAST(qty AS SIGNED) < 0
FROM stg_transactions
ORDER BY clean_date, CAST(transaction_id AS UNSIGNED), CAST(qty AS SIGNED) DESC;

-- B4. Rows before and after cleaning
SELECT 'customer' AS table_name, (SELECT COUNT(*) FROM stg_customer) AS raw_rows,
       (SELECT COUNT(*) FROM customer) AS clean_rows
UNION ALL
SELECT 'prod_cat_info', (SELECT COUNT(*) FROM stg_prod_cat_info), (SELECT COUNT(*) FROM prod_cat_info)
UNION ALL
SELECT 'transactions', (SELECT COUNT(*) FROM stg_transactions), (SELECT COUNT(*) FROM transactions);
