# Retail Store Analytics

Business questions answered with SQL

Prepared by Nabamit Dutta

This is the Markdown copy of [Retail_Store_Analytics_Report.pdf](Retail_Store_Analytics_Report.pdf).

| Item | Details |
|---|---|
| Database | retail_store_analytics, on a local MySQL 8.0 server |
| Tables | customer (5,647 rows), transactions (23,040 rows), prod_cat_info (23 rows) |
| Period | 25 January 2011 to 28 February 2014 |
| Currency | Amounts are in rupees (₹) and include 10.5% tax |
| Checks | 23 of 23 data tests passed |

## Key findings

- Net revenue is **₹48.61 million**: gross sales of ₹54.45 million less ₹5.84 million of returns (10.7%).
- Revenue is flat: ₹14.74 million in 2011, ₹15.92 million in 2012 and ₹15.71 million in 2013.
- **e-Shop** is the largest channel with 41% of net revenue, and **Books** is the largest category with 26%.
- **104 sales were refunded more than once.** The extra refunds are worth ₹289,865.
- New buyers fell from 1,124 in 2011 Q2 to 52 in 2013 Q4, so revenue now depends on existing customers.
- 944 **At-risk** customers bring in 20% of net revenue but last bought about 440 days ago.
- Age, gender and store type make little difference to what people buy or spend.

## Recommendations

1. **Check the repeated refunds.** Review the 104 sales in Q21, and block a second full refund on the same transaction.
2. **Win back the At-risk customers.** They already buy often and are worth about ₹10,300 each.
3. **Bring in new customers.** New buyers have fallen in every quarter since mid-2011.
4. **Protect e-Shop, but keep the other channels.** The other three together still bring in 59% of net revenue.
5. **Reduce returns, starting with Bags.** One percentage point fewer returns is worth about ₹0.54 million over the period.
6. **Target by buying behaviour, not by age or gender.** Spend per customer is almost the same in every group.

## Contents

- [Key findings](#key-findings)
- [Recommendations](#recommendations)
- [Data and cleaning](#data-and-cleaning)
- [Data preparation questions](#data-preparation-questions)
  - [Q1. How many rows are in each table, and how many are return transactions?](#q1-how-many-rows-are-in-each-table-and-how-many-are-return-transactions)
  - [Q2. What time range does the data cover, in days, months and years?](#q2-what-time-range-does-the-data-cover-in-days-months-and-years)
  - [Q3. Which category does the subcategory "DIY" belong to?](#q3-which-category-does-the-subcategory-diy-belong-to)
- [Business questions](#business-questions)
  - [Q4. Which channel (store type) is used most often?](#q4-which-channel-store-type-is-used-most-often)
  - [Q5a. How many male and female customers are there?](#q5a-how-many-male-and-female-customers-are-there)
  - [Q5b. Which city has the most customers?](#q5b-which-city-has-the-most-customers)
  - [Q6a. Which subcategories are under Books?](#q6a-which-subcategories-are-under-books)
  - [Q6b. What is the largest quantity ever ordered in one transaction?](#q6b-what-is-the-largest-quantity-ever-ordered-in-one-transaction)
  - [Q7. What is the net revenue from Electronics and Books?](#q7-what-is-the-net-revenue-from-electronics-and-books)
  - [Q8. Which customers have more than 10 transactions, not counting returns?](#q8-which-customers-have-more-than-10-transactions-not-counting-returns)
  - [Q9. What is the revenue from Electronics and Clothing at Flagship stores?](#q9-what-is-the-revenue-from-electronics-and-clothing-at-flagship-stores)
  - [Q10. How much do male customers spend on Electronics, by subcategory?](#q10-how-much-do-male-customers-spend-on-electronics-by-subcategory)
  - [Q11. What share of sales and of returns comes from each of the top 5 subcategories by sales?](#q11-what-share-of-sales-and-of-returns-comes-from-each-of-the-top-5-subcategories-by-sales)
  - [Q12. What is the net revenue from customers aged 25 to 35 in the last 30 days of data?](#q12-what-is-the-net-revenue-from-customers-aged-25-to-35-in-the-last-30-days-of-data)
  - [Q13. Which category has the highest value of returns in the last 3 months of data?](#q13-which-category-has-the-highest-value-of-returns-in-the-last-3-months-of-data)
  - [Q14. Which store type sells the most by value and by quantity?](#q14-which-store-type-sells-the-most-by-value-and-by-quantity)
  - [Q15. Which categories have an average revenue per transaction above the overall average?](#q15-which-categories-have-an-average-revenue-per-transaction-above-the-overall-average)
  - [Q16. What is the average and total revenue by subcategory for the top 5 categories by quantity sold?](#q16-what-is-the-average-and-total-revenue-by-subcategory-for-the-top-5-categories-by-quantity-sold)
- [Key management questions](#key-management-questions)
  - [Q17. What are gross sales, returns and net revenue, in total and by year?](#q17-what-are-gross-sales-returns-and-net-revenue-in-total-and-by-year)
  - [Q18. How much net revenue does each category bring in through each channel?](#q18-how-much-net-revenue-does-each-category-bring-in-through-each-channel)
  - [Q19. Which age groups do the customers belong to, and how much does each group spend?](#q19-which-age-groups-do-the-customers-belong-to-and-how-much-does-each-group-spend)
  - [Q20. Who are the 10 most valuable customers by net spend?](#q20-who-are-the-10-most-valuable-customers-by-net-spend)
  - [Q21. Which sales were refunded more than once, and what did the extra refunds cost?](#q21-which-sales-were-refunded-more-than-once-and-what-did-the-extra-refunds-cost)
- [Advanced analysis](#advanced-analysis)
  - [Q22. Who are the top 3 customers by net spend in each city? (RANK)](#q22-who-are-the-top-3-customers-by-net-spend-in-each-city-rank)
  - [Q23. How does net revenue change from month to month? (LAG)](#q23-how-does-net-revenue-change-from-month-to-month-lag)
  - [Q24. Which RFM segments should marketing target? (NTILE)](#q24-which-rfm-segments-should-marketing-target-ntile)
  - [Q25. Where are return rates highest, by category?](#q25-where-are-return-rates-highest-by-category)
  - [Q26. Do customers come back? Cohorts by first purchase quarter](#q26-do-customers-come-back-cohorts-by-first-purchase-quarter)
- [Testing](#testing)
  - [T1. All test results](#t1-all-test-results)
  - [T2. Summary](#t2-summary)
  - [T3. Chi-square test. H0: the category mix is the same in every store type.](#t3-chi-square-test-h0-the-category-mix-is-the-same-in-every-store-type)
  - [T4. Welch t-test. H0: men and women spend the same on average per purchase (sales only).](#t4-welch-t-test-h0-men-and-women-spend-the-same-on-average-per-purchase-sales-only)

## Data and cleaning

The three CSV files were loaded as text into staging tables, investigated, and then converted into clean tables with proper types and keys.

| Check | Finding | Action |
|---|---|---|
| Dates | Two formats: 13,929 rows dd-mm-yyyy and 9,124 rows d/m/yyyy | Both read as day first and stored as DATE |
| Duplicates | 13 exact duplicate rows, all of them returns | Removed: 23,053 rows became 23,040 |
| Missing values | 2 customers without gender, 2 without city | Kept as NULL, shown as Unknown |
| Returns | 2,164 rows with negative quantity, rate and total | Kept and marked with is_return |
| Keys | transaction_id repeats, because a return reuses the id of its sale | New primary key tran_key added |
| Product codes | Subcategory codes repeat across categories | Joined on both codes, with a foreign key |
| Repeated refunds | 104 sales are refunded in full 2 or 3 times | Kept and reported in Q21 |
| Returns without a sale | 2 returns have no sale in the data | Kept and reported |

### How the numbers are defined

- **Gross sales**: total amount of all sale rows.
- **Returns**: total amount of all return rows, which are negative in the data.
- **Net revenue**: gross sales plus the negative returns.
- **Today**: the last date in the data, 28 February 2014. Ages and “last 30 days” are measured from it.
- **Limits**: 2011 starts on 25 January, and the last sale is on 20 February 2014. Only returns appear after that date.

## Data preparation questions

### Q1. How many rows are in each table, and how many are return transactions?

**Database:** `retail_store_analytics` | **Tables:** `customer`, `transactions`, `prod_cat_info`

**SQL query**

```sql
SELECT 'customer' AS table_name, COUNT(*) AS total_rows, NULL AS return_rows FROM customer
UNION ALL
SELECT 'prod_cat_info', COUNT(*), NULL FROM prod_cat_info
UNION ALL
SELECT 'transactions', COUNT(*), SUM(is_return) FROM transactions;
```

**Result**

| table_name | total_rows | return_rows |
|---|---|---|
| customer | 5647 | NULL |
| prod_cat_info | 23 | NULL |
| transactions | 23040 | 2164 |

**Answer:** The clean data has 5,647 customers, 23 product subcategories and 23,040 transactions. 2,164 of the transactions are returns.

### Q2. What time range does the data cover, in days, months and years?

**Database:** `retail_store_analytics` | **Tables:** `transactions`

**SQL query**

```sql
SELECT MIN(tran_date) AS first_date,
       MAX(tran_date) AS last_date,
       DATEDIFF(MAX(tran_date), MIN(tran_date)) + 1 AS days_covered,
       TIMESTAMPDIFF(MONTH, MIN(tran_date), MAX(tran_date)) AS full_months,
       TIMESTAMPDIFF(YEAR, MIN(tran_date), MAX(tran_date)) AS full_years
FROM transactions;
```

**Result**

| first_date | last_date | days_covered | full_months | full_years |
|---|---|---|---|---|
| 2011-01-25 | 2014-02-28 | 1131 | 37 | 3 |

**Answer:** The data runs from 25 Jan 2011 to 28 Feb 2014: 1,131 days, which is 37 full months or 3 full years.

### Q3. Which category does the subcategory "DIY" belong to?

**Database:** `retail_store_analytics` | **Tables:** `prod_cat_info`

**SQL query**

```sql
SELECT prod_cat, prod_subcat
FROM prod_cat_info
WHERE prod_subcat = 'DIY';
```

**Result**

| prod_cat | prod_subcat |
|---|---|
| Books | DIY |

**Answer:** DIY belongs to Books.

## Business questions

### Q4. Which channel (store type) is used most often?

**Database:** `retail_store_analytics` | **Tables:** `transactions`

**SQL query**

```sql
SELECT store_type,
       SUM(NOT is_return) AS sales_count,
       SUM(is_return) AS return_count,
       COUNT(*) AS all_transactions,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_transactions
FROM transactions
GROUP BY store_type
ORDER BY all_transactions DESC;
```

**Result**

| store_type | sales_count | return_count | all_transactions | pct_of_transactions |
|---|---|---|---|---|
| e-Shop | 8429 | 875 | 9304 | 40.4 |
| MBR | 4210 | 450 | 4660 | 20.2 |
| Flagship store | 4145 | 430 | 4575 | 19.9 |
| TeleShop | 4092 | 409 | 4501 | 19.5 |

**Answer:** e-Shop is used most, with 9,304 transactions (40.4%). That is about twice as many as any other channel.

### Q5a. How many male and female customers are there?

**Database:** `retail_store_analytics` | **Tables:** `customer`

**SQL query**

```sql
SELECT COALESCE(gender, 'Unknown') AS gender,
       COUNT(*) AS customers,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_customers
FROM customer
GROUP BY customer.gender
ORDER BY customers DESC;
```

**Result**

| gender | customers | pct_of_customers |
|---|---|---|
| M | 2892 | 51.2 |
| F | 2753 | 48.8 |
| Unknown | 2 | 0.0 |

**Answer:** There are 2,892 male and 2,753 female customers. Gender is unknown for 2.

### Q5b. Which city has the most customers?

**Database:** `retail_store_analytics` | **Tables:** `customer`

**SQL query**

```sql
SELECT COALESCE(city_code, 'Unknown') AS city_code,
       COUNT(*) AS customers,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_customers
FROM customer
GROUP BY customer.city_code
ORDER BY customers DESC;
```

**Result**

| city_code | customers | pct_of_customers |
|---|---|---|
| 3 | 595 | 10.5 |
| 5 | 586 | 10.4 |
| 4 | 582 | 10.3 |
| 7 | 575 | 10.2 |
| 2 | 564 | 10.0 |
| 8 | 562 | 10.0 |
| 10 | 558 | 9.9 |
| 1 | 551 | 9.8 |
| 9 | 546 | 9.7 |
| 6 | 526 | 9.3 |
| Unknown | 2 | 0.0 |

**Answer:** City 3 has the most customers (595), but the ten cities are close in size: the smallest has 526.

### Q6a. Which subcategories are under Books?

**Database:** `retail_store_analytics` | **Tables:** `prod_cat_info`

**SQL query**

```sql
SELECT prod_sub_cat_code, prod_subcat
FROM prod_cat_info
WHERE prod_cat = 'Books'
ORDER BY prod_sub_cat_code;
```

**Result**

| prod_sub_cat_code | prod_subcat |
|---|---|
| 3 | Comics |
| 6 | DIY |
| 7 | Fiction |
| 10 | Non-Fiction |
| 11 | Children |
| 12 | Academic |

**Answer:** Books has six subcategories: Comics, DIY, Fiction, Non-Fiction, Children and Academic.

### Q6b. What is the largest quantity ever ordered in one transaction?

**Database:** `retail_store_analytics` | **Tables:** `transactions`

**SQL query**

```sql
SELECT MAX(qty) AS max_quantity,
       SUM(qty = 5) AS sales_with_quantity_5
FROM transactions
WHERE is_return = 0;
```

**Result**

| max_quantity | sales_with_quantity_5 |
|---|---|
| 5 | 4259 |

**Answer:** The largest quantity in one transaction is 5. It is common: 4,259 sales have it.

### Q7. What is the net revenue from Electronics and Books?

**Database:** `retail_store_analytics` | **Tables:** `transactions`, `prod_cat_info`

**SQL query**

```sql
SELECT COALESCE(p.prod_cat, 'Both categories') AS prod_cat,
       ROUND(SUM(t.total_amt), 2) AS net_revenue
FROM transactions t
JOIN prod_cat_info p
  ON p.prod_cat_code = t.prod_cat_code AND p.prod_sub_cat_code = t.prod_subcat_code
WHERE p.prod_cat IN ('Electronics', 'Books')
GROUP BY p.prod_cat WITH ROLLUP;
```

**Result**

| prod_cat | net_revenue |
|---|---|
| Books | 12832592.63 |
| Electronics | 10730705.83 |
| Both categories | 23563298.46 |

**Answer:** Electronics and Books bring in ₹23.56 million net: ₹12.83 million from Books and ₹10.73 million from Electronics.

### Q8. Which customers have more than 10 transactions, not counting returns?

**Database:** `retail_store_analytics` | **Tables:** `transactions`

**SQL query**

```sql
SELECT cust_id,
       COUNT(*) AS purchases,
       ROUND(SUM(total_amt), 2) AS gross_spend
FROM transactions
WHERE is_return = 0
GROUP BY cust_id
HAVING COUNT(*) > 10
ORDER BY purchases DESC, gross_spend DESC;
```

**Result**

| cust_id | purchases | gross_spend |
|---|---|---|
| 274227 | 11 | 32481.48 |
| 270535 | 11 | 31969.86 |
| 272741 | 11 | 29264.82 |
| 266794 | 11 | 28117.83 |
| 270803 | 11 | 22162.99 |
| 273014 | 11 | 16802.63 |

**Answer:** Only 6 customers have more than 10 purchases, and each of them has exactly 11.

### Q9. What is the revenue from Electronics and Clothing at Flagship stores?

**Database:** `retail_store_analytics` | **Tables:** `transactions`, `prod_cat_info`

**SQL query**

```sql
SELECT COALESCE(p.prod_cat, 'Both categories') AS prod_cat,
       ROUND(SUM(t.total_amt), 2) AS net_revenue
FROM transactions t
JOIN prod_cat_info p
  ON p.prod_cat_code = t.prod_cat_code AND p.prod_sub_cat_code = t.prod_subcat_code
WHERE p.prod_cat IN ('Electronics', 'Clothing')
  AND t.store_type = 'Flagship store'
GROUP BY p.prod_cat WITH ROLLUP;
```

**Result**

| prod_cat | net_revenue |
|---|---|
| Clothing | 1194423.23 |
| Electronics | 2215136.04 |
| Both categories | 3409559.27 |

**Answer:** Flagship stores earn ₹3.41 million net from these two categories: ₹2.22 million from Electronics and ₹1.19 million from Clothing.

### Q10. How much do male customers spend on Electronics, by subcategory?

**Database:** `retail_store_analytics` | **Tables:** `customer`, `transactions`, `prod_cat_info`

**SQL query**

```sql
SELECT COALESCE(p.prod_subcat, 'All Electronics') AS prod_subcat,
       ROUND(SUM(t.total_amt), 2) AS net_revenue
FROM transactions t
JOIN customer c ON c.customer_id = t.cust_id
JOIN prod_cat_info p
  ON p.prod_cat_code = t.prod_cat_code AND p.prod_sub_cat_code = t.prod_subcat_code
WHERE c.gender = 'M' AND p.prod_cat = 'Electronics'
GROUP BY p.prod_subcat WITH ROLLUP;
```

**Result**

| prod_subcat | net_revenue |
|---|---|
| Audio and video | 1138983.17 |
| Cameras | 1172702.25 |
| Computers | 1091417.34 |
| Mobiles | 1197531.60 |
| Personal Appliances | 1110717.27 |
| All Electronics | 5711351.62 |

**Answer:** Male customers spend ₹5.71 million net on Electronics. Mobiles is the largest subcategory at ₹1.20 million, but the five are close.

### Q11. What share of sales and of returns comes from each of the top 5 subcategories by sales?

**Database:** `retail_store_analytics` | **Tables:** `transactions`, `prod_cat_info`

**SQL query**

```sql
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
```

**Result**

| prod_cat | prod_subcat | gross_sales | pct_of_sales | pct_of_returns |
|---|---|---|---|---|
| Electronics | Mobiles | 2508648.35 | 4.61 | 4.36 |
| Books | Fiction | 2492901.00 | 4.58 | 4.46 |
| Books | Children | 2474657.45 | 4.54 | 4.50 |
| Footwear | Kids | 2428845.25 | 4.46 | 4.86 |
| Home and kitchen | Tools | 2393433.32 | 4.40 | 4.16 |

**Answer:** Mobiles sells the most (4.61% of gross sales). Footwear Kids is the only one of the five with a larger share of returns (4.86%) than of sales (4.46%).

### Q12. What is the net revenue from customers aged 25 to 35 in the last 30 days of data?

**Database:** `retail_store_analytics` | **Tables:** `customer`, `transactions`

**SQL query**

```sql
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
```

**Result**

| from_date | to_date | customers | net_revenue |
|---|---|---|---|
| 2014-01-30 | 2014-02-28 | 177 | 385940.04 |

**Answer:** Customers aged 25 to 35 bring in ₹385,940 net in the last 30 days. Sales stop on 20 Feb 2014 and only returns follow, so a full 30 days would be higher.

### Q13. Which category has the highest value of returns in the last 3 months of data?

**Database:** `retail_store_analytics` | **Tables:** `transactions`, `prod_cat_info`

**SQL query**

```sql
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
```

**Result**

| prod_cat | return_rows | returned_value |
|---|---|---|
| Books | 48 | 134408.89 |
| Home and kitchen | 34 | 104337.42 |
| Clothing | 33 | 90337.07 |
| Electronics | 30 | 86669.57 |
| Footwear | 24 | 62289.96 |
| Bags | 13 | 28657.07 |

**Answer:** Books has the highest value of returns in the last 3 months: ₹134,409. Books is also the category that sells the most.

### Q14. Which store type sells the most by value and by quantity?

**Database:** `retail_store_analytics` | **Tables:** `transactions`

**SQL query**

```sql
SELECT store_type,
       ROUND(SUM(CASE WHEN is_return = 0 THEN total_amt END), 2) AS gross_sales,
       SUM(CASE WHEN is_return = 0 THEN qty END) AS quantity_sold,
       ROUND(SUM(total_amt), 2) AS net_revenue,
       SUM(qty) AS net_quantity
FROM transactions
GROUP BY store_type
ORDER BY gross_sales DESC;
```

**Result**

| store_type | gross_sales | quantity_sold | net_revenue | net_quantity |
|---|---|---|---|---|
| e-Shop | 22185609.88 | 25435 | 19842623.13 | 22790 |
| MBR | 10908536.80 | 12581 | 9674941.32 | 11195 |
| Flagship store | 10906619.62 | 12460 | 9721596.63 | 11142 |
| TeleShop | 10453118.78 | 12225 | 9372133.75 | 10993 |

**Answer:** e-Shop leads on both measures: ₹22.19 million gross sales and 25,435 items sold.

### Q15. Which categories have an average revenue per transaction above the overall average?

**Database:** `retail_store_analytics` | **Tables:** `transactions`, `prod_cat_info`

**SQL query**

```sql
SELECT p.prod_cat,
       ROUND(AVG(t.total_amt), 2) AS avg_revenue,
       (SELECT ROUND(AVG(total_amt), 2) FROM transactions) AS overall_avg
FROM transactions t
JOIN prod_cat_info p
  ON p.prod_cat_code = t.prod_cat_code AND p.prod_sub_cat_code = t.prod_subcat_code
GROUP BY p.prod_cat
HAVING AVG(t.total_amt) > (SELECT AVG(total_amt) FROM transactions)
ORDER BY avg_revenue DESC;
```

**Result**

| prod_cat | avg_revenue | overall_avg |
|---|---|---|
| Electronics | 2192.18 | 2109.87 |
| Books | 2115.49 | 2109.87 |
| Clothing | 2111.87 | 2109.87 |

**Answer:** Electronics (₹2,192), Books (₹2,115) and Clothing (₹2,112) are above the overall average of ₹2,110. Only Electronics is clearly above it.

### Q16. What is the average and total revenue by subcategory for the top 5 categories by quantity sold?

**Database:** `retail_store_analytics` | **Tables:** `transactions`, `prod_cat_info`

**SQL query**

```sql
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
```

**Result**

| prod_cat | category_qty | prod_subcat | avg_revenue | total_revenue |
|---|---|---|---|---|
| Books | 16410 | Fiction | 2140.22 | 2232250.28 |
| Books | 16410 | Children | 2136.67 | 2211450.87 |
| Books | 16410 | Non-Fiction | 2136.68 | 2143092.25 |
| Books | 16410 | Comics | 2040.35 | 2101557.51 |
| Books | 16410 | DIY | 2108.37 | 2085180.31 |
| Books | 16410 | Academic | 2131.53 | 2059061.42 |
| Electronics | 13558 | Mobiles | 2188.18 | 2253820.99 |
| Electronics | 13558 | Audio and video | 2247.96 | 2140057.92 |
| Electronics | 13558 | Cameras | 2165.88 | 2133390.35 |
| Electronics | 13558 | Personal Appliances | 2178.68 | 2113320.24 |
| Electronics | 13558 | Computers | 2181.75 | 2090116.34 |
| Home and kitchen | 11186 | Tools | 2026.69 | 2150318.95 |
| Home and kitchen | 11186 | Bath | 2065.44 | 2110883.71 |
| Home and kitchen | 11186 | Furnishing | 2084.01 | 2098595.01 |
| Home and kitchen | 11186 | Kitchen | 2012.37 | 2084814.55 |
| Footwear | 8129 | Kids | 2125.99 | 2145126.56 |
| Footwear | 8129 | Women | 1995.53 | 2089320.74 |
| Footwear | 8129 | Mens | 2118.57 | 1991457.52 |
| Clothing | 8068 | Kids | 2136.60 | 2110959.96 |
| Clothing | 8068 | Women | 2071.79 | 2082147.08 |
| Clothing | 8068 | Mens | 2128.26 | 2058030.46 |

**Answer:** The top five categories by quantity are Books, Electronics, Home and kitchen, Footwear and Clothing. Mobiles has the highest total revenue (₹2.25 million); Audio and video has the highest average (₹2,248).

## Key management questions

### Q17. What are gross sales, returns and net revenue, in total and by year?

**Database:** `retail_store_analytics` | **Tables:** `transactions`

**SQL query**

```sql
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
```

**Result**

| sales_year | gross_sales | returns_value | net_revenue | returns_pct_of_gross |
|---|---|---|---|---|
| 2011 | 16543508.61 | -1800094.73 | 14743413.88 | 10.9 |
| 2012 | 17807610.93 | -1889354.42 | 15918256.51 | 10.6 |
| 2013 | 17570548.65 | -1856566.86 | 15713981.79 | 10.6 |
| 2014 | 2532216.90 | -296574.27 | 2235642.63 | 11.7 |
| Total | 54453885.07 | -5842590.26 | 48611294.81 | 10.7 |

**Answer:** Gross sales are ₹54.45 million, returns ₹5.84 million (10.7% of gross) and net revenue ₹48.61 million. Net revenue rose 8.0% in 2012 and fell 1.3% in 2013. 2011 starts on 25 January and 2014 covers only two months.

### Q18. How much net revenue does each category bring in through each channel?

**Database:** `retail_store_analytics` | **Tables:** `transactions`, `prod_cat_info`

**SQL query**

```sql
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
```

**Result**

| prod_cat | e_shop | mbr | flagship | teleshop | net_revenue |
|---|---|---|---|---|---|
| Books | 5297161 | 2496039 | 2493678 | 2545714 | 12832593 |
| Electronics | 4429143 | 2107970 | 2215136 | 1978457 | 10730706 |
| Home and kitchen | 3327977 | 1822404 | 1713004 | 1581227 | 8444612 |
| Clothing | 2527194 | 1287686 | 1194423 | 1241834 | 6251137 |
| Footwear | 2643215 | 1112164 | 1234807 | 1235719 | 6225905 |
| Bags | 1617933 | 848679 | 870549 | 789181 | 4126342 |
| All categories | 19842623 | 9674941 | 9721597 | 9372134 | 48611295 |

**Answer:** e-Shop is the largest channel in every category and brings in ₹19.84 million (41% of net revenue). Books is the largest category in every channel.

### Q19. Which age groups do the customers belong to, and how much does each group spend?

**Database:** `retail_store_analytics` | **Tables:** `customer`, `transactions`

**SQL query**

```sql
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
```

**Result**

| age_group | youngest | oldest | customers | pct_of_customers | net_revenue | net_spend_per_customer |
|---|---|---|---|---|---|---|
| Under 25 | 21 | 24 | 944 | 16.7 | 8049448.75 | 8526.96 |
| 25-35 | 25 | 35 | 2710 | 48.0 | 23264613.65 | 8584.73 |
| Over 35 | 36 | 44 | 1993 | 35.3 | 17297232.42 | 8678.99 |

**Answer:** Customers were 21 to 44 years old at the end of the data. The 25-35 group is the largest (48.0%), but all groups spend about the same per customer, ₹8,500 to ₹8,700.

### Q20. Who are the 10 most valuable customers by net spend?

**Database:** `retail_store_analytics` | **Tables:** `customer`, `transactions`

**SQL query**

```sql
SELECT t.cust_id, COALESCE(c.gender, 'Unknown') AS gender, c.city_code,
       SUM(NOT t.is_return) AS purchases,
       SUM(t.is_return) AS return_rows,
       ROUND(SUM(t.total_amt), 2) AS net_spend
FROM transactions t
JOIN customer c ON c.customer_id = t.cust_id
GROUP BY t.cust_id, c.gender, c.city_code
ORDER BY net_spend DESC
LIMIT 10;
```

**Result**

| cust_id | gender | city_code | purchases | return_rows | net_spend |
|---|---|---|---|---|---|
| 271834 | M | 9 | 10 | 1 | 41510.43 |
| 273140 | F | 2 | 9 | 0 | 35861.67 |
| 272354 | M | 10 | 10 | 0 | 33954.44 |
| 267419 | F | 10 | 8 | 1 | 33828.47 |
| 274948 | M | 8 | 10 | 1 | 33158.84 |
| 270908 | M | 5 | 10 | 1 | 32401.92 |
| 270535 | F | 7 | 11 | 0 | 31969.86 |
| 272799 | F | 6 | 9 | 0 | 31336.70 |
| 274227 | M | 6 | 11 | 1 | 31119.01 |
| 274747 | F | 3 | 8 | 1 | 30512.37 |

**Answer:** Customer 271834 is the most valuable, with ₹41,510 net spend. The rest of the top 10 are between ₹30,512 and ₹35,862.

### Q21. Which sales were refunded more than once, and what did the extra refunds cost?

**Database:** `retail_store_analytics` | **Tables:** `transactions`

**SQL query**

```sql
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
```

**Result**

| sales_refunded_again | extra_refund_rows | extra_refund_value | pct_of_all_returns |
|---|---|---|---|
| 104 | 105 | 289864.71 | 5.0 |

**Answer:** 104 sales were refunded in full more than once, on different dates. The 105 extra refunds are worth ₹289,865, or 5.0% of all returns. They may be real double refunds or a recording error, so the client should check them.

## Advanced analysis

### Q22. Who are the top 3 customers by net spend in each city? (RANK)

**Database:** `retail_store_analytics` | **Tables:** `customer`, `transactions`

**SQL query**

```sql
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
```

**Result**

| city_code | city_rank | customer_id | net_spend |
|---|---|---|---|
| 1 | 1 | 273398 | 27674.73 |
| 1 | 2 | 272416 | 27216.15 |
| 1 | 3 | 266841 | 26939.90 |
| 2 | 1 | 273140 | 35861.67 |
| 2 | 2 | 274306 | 27643.79 |
| 2 | 3 | 272482 | 27609.53 |
| 3 | 1 | 274747 | 30512.37 |
| 3 | 2 | 272633 | 30482.53 |
| 3 | 3 | 269168 | 29063.71 |
| 4 | 1 | 270131 | 28269.22 |
| 4 | 2 | 269451 | 27338.81 |
| 4 | 3 | 269125 | 26747.63 |
| 5 | 1 | 270908 | 32401.92 |
| 5 | 2 | 267634 | 30081.42 |
| 5 | 3 | 273913 | 29299.08 |
| 6 | 1 | 272799 | 31336.70 |
| 6 | 2 | 274227 | 31119.01 |
| 6 | 3 | 271498 | 30493.58 |
| 7 | 1 | 270535 | 31969.86 |
| 7 | 2 | 272428 | 29597.43 |
| 7 | 3 | 272741 | 29264.82 |
| 8 | 1 | 274948 | 33158.84 |
| 8 | 2 | 274923 | 29777.54 |
| 8 | 3 | 274787 | 27721.14 |
| 9 | 1 | 271834 | 41510.43 |
| 9 | 2 | 267832 | 28343.25 |
| 9 | 3 | 272518 | 28142.14 |
| 10 | 1 | 272354 | 33954.44 |
| 10 | 2 | 267419 | 33828.47 |
| 10 | 3 | 270561 | 27705.67 |

**Answer:** The list gives the three best customers in each of the 10 cities. The leaders spend between ₹27,675 (city 1) and ₹41,510 (city 9).

### Q23. How does net revenue change from month to month? (LAG)

**Database:** `retail_store_analytics` | **Tables:** `transactions`

**SQL query**

```sql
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
```

**Result**

| sales_month | net_revenue | change_amount | change_pct |
|---|---|---|---|
| 2011-01 | 337307.88 | NULL | NULL |
| 2011-02 | 1087283.54 | 749975.66 | 222.3 |
| 2011-03 | 1376537.18 | 289253.64 | 26.6 |
| 2011-04 | 1379838.92 | 3301.74 | 0.2 |
| 2011-05 | 1174157.53 | -205681.39 | -14.9 |
| 2011-06 | 1226771.00 | 52613.47 | 4.5 |
| 2011-07 | 1310933.33 | 84162.33 | 6.9 |
| 2011-08 | 1230637.40 | -80295.93 | -6.1 |
| 2011-09 | 1437136.48 | 206499.09 | 16.8 |
| 2011-10 | 1399860.41 | -37276.07 | -2.6 |
| 2011-11 | 1450866.11 | 51005.70 | 3.6 |
| 2011-12 | 1332084.13 | -118781.98 | -8.2 |
| 2012-01 | 1207435.71 | -124648.42 | -9.4 |
| 2012-02 | 1306702.28 | 99266.57 | 8.2 |
| 2012-03 | 1440357.56 | 133655.28 | 10.2 |
| 2012-04 | 1214127.59 | -226229.97 | -15.7 |
| 2012-05 | 1351648.16 | 137520.57 | 11.3 |
| 2012-06 | 1295998.15 | -55650.01 | -4.1 |
| 2012-07 | 1246654.37 | -49343.78 | -3.8 |
| 2012-08 | 1325005.50 | 78351.13 | 6.3 |
| 2012-09 | 1320331.35 | -4674.15 | -0.4 |
| 2012-10 | 1413123.73 | 92792.38 | 7.0 |
| 2012-11 | 1379593.61 | -33530.12 | -2.4 |
| 2012-12 | 1417278.53 | 37684.92 | 2.7 |
| 2013-01 | 1378639.99 | -38638.54 | -2.7 |
| 2013-02 | 1194731.53 | -183908.47 | -13.3 |
| 2013-03 | 1465626.70 | 270895.17 | 22.7 |
| 2013-04 | 1276018.64 | -189608.06 | -12.9 |
| 2013-05 | 1286049.83 | 10031.19 | 0.8 |
| 2013-06 | 1254308.71 | -31741.13 | -2.5 |
| 2013-07 | 1226628.46 | -27680.25 | -2.2 |
| 2013-08 | 1397714.50 | 171086.05 | 13.9 |
| 2013-09 | 1339146.19 | -58568.32 | -4.2 |
| 2013-10 | 1368587.81 | 29441.62 | 2.2 |
| 2013-11 | 1269408.53 | -99179.28 | -7.2 |
| 2013-12 | 1257120.93 | -12287.60 | -1.0 |
| 2014-01 | 1500564.59 | 243443.66 | 19.4 |
| 2014-02 | 735078.05 | -765486.54 | -51.0 |

**Answer:** Monthly net revenue moves between about ₹1.09 and ₹1.50 million with no lasting trend, leaving aside January 2011, which is a partial month. The 51% drop in February 2014 is mostly missing data: the last sale is on 20 February.

### Q24. Which RFM segments should marketing target? (NTILE)

**Database:** `retail_store_analytics` | **Tables:** `transactions`

Each score runs from 1 (worst) to 5 (best). customer_id breaks ties, so the result is repeatable.

**SQL query**

```sql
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
```

**Result**

| segment | customers | pct_of_customers | avg_recency_days | avg_purchases | avg_net_spend | pct_of_net_revenue |
|---|---|---|---|---|---|---|
| Champions | 906 | 16.5 | 73 | 6.1 | 15814.32 | 29.5 |
| At-risk | 944 | 17.1 | 440 | 4.5 | 10311.95 | 20.0 |
| Loyal | 1453 | 26.4 | 143 | 4.5 | 9588.96 | 28.7 |
| Recent, low frequency | 944 | 17.1 | 137 | 2.3 | 5146.16 | 10.0 |
| Lost | 1259 | 22.9 | 586 | 2.0 | 4573.72 | 11.8 |

**Answer:** Target the At-risk group first: 944 customers who made 4.5 purchases on average and bring in 20.0% of net revenue, but last bought about 440 days ago. Champions are 16.5% of customers and 29.5% of net revenue, so they are the group to keep.

### Q25. Where are return rates highest, by category?

**Database:** `retail_store_analytics` | **Tables:** `transactions`, `prod_cat_info`

**SQL query**

```sql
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
```

**Result**

| prod_cat | sales_count | return_count | return_rate_pct | returned_value_pct |
|---|---|---|---|---|
| Bags | 1789 | 208 | 11.6 | 11.9 |
| Clothing | 2676 | 284 | 10.6 | 11.6 |
| Footwear | 2708 | 288 | 10.6 | 10.7 |
| Books | 5486 | 580 | 10.6 | 10.8 |
| Home and kitchen | 3732 | 394 | 10.6 | 11.0 |
| Electronics | 4485 | 410 | 9.1 | 9.4 |

**Answer:** Bags has the highest return rate (11.6% of sales) and Electronics the lowest (9.1%). The other four categories are all at 10.6%.

### Q26. Do customers come back? Cohorts by first purchase quarter

**Database:** `retail_store_analytics` | **Tables:** `transactions`

Each column is the share of the cohort that bought again N quarters after the first one. NULL means that quarter is outside the data. 2014 Q1 is incomplete, so it is left out.

**SQL query**

```sql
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
```

**Result**

| first_purchase | customers | avg_active_quarters | q1_pct | q2_pct | q4_pct | q8_pct |
|---|---|---|---|---|---|---|
| 2011 Q1 | 1094 | 3.8 | 24.7 | 25.9 | 22.8 | 26.2 |
| 2011 Q2 | 1124 | 3.7 | 29.2 | 27.0 | 25.7 | 25.9 |
| 2011 Q3 | 908 | 3.3 | 25.7 | 26.4 | 21.6 | 23.2 |
| 2011 Q4 | 664 | 3.1 | 24.5 | 26.4 | 29.7 | 27.3 |
| 2012 Q1 | 481 | 2.9 | 27.2 | 25.2 | 26.6 | NULL |
| 2012 Q2 | 370 | 2.5 | 24.1 | 25.1 | 25.1 | NULL |
| 2012 Q3 | 274 | 2.3 | 23.7 | 25.9 | 27.0 | NULL |
| 2012 Q4 | 199 | 1.9 | 18.6 | 20.1 | 25.6 | NULL |
| 2013 Q1 | 121 | 1.9 | 24.0 | 31.4 | NULL | NULL |
| 2013 Q2 | 103 | 1.6 | 36.9 | 24.3 | NULL | NULL |
| 2013 Q3 | 83 | 1.3 | 30.1 | NULL | NULL | NULL |
| 2013 Q4 | 52 | 1.0 | NULL | NULL | NULL | NULL |

**Answer:** Yes. In most cohorts, about a quarter of the customers buy again in any later quarter, even two years on. But new buyers fall from 1,124 in 2011 Q2 to 52 in 2013 Q4. Early cohorts also include people who were already customers before the data starts.

## Testing

Each data test compares an expected value with the value in the database. The full test file is [03_tests.sql](../testing/03_tests.sql).

### T1. All test results

**Database:** `retail_store_analytics` | **Tables:** `test_results`

**SQL query**

```sql
SELECT test_no, test_area, test_name, expected, actual, status
FROM test_results
ORDER BY test_no;
```

**Result**

| test_no | test_area | test_name | expected | actual | status |
|---|---|---|---|---|---|
| 1 | Row count | Raw transactions loaded | 23053.000 | 23053.000 | PASS |
| 2 | Row count | Clean transactions after removing 13 duplicates | 23040.000 | 23040.000 | PASS |
| 3 | Row count | Clean customers | 5647.000 | 5647.000 | PASS |
| 4 | Row count | Clean product rows | 23.000 | 23.000 | PASS |
| 5 | Cleaning | Exact duplicate transactions left | 0.000 | 0.000 | PASS |
| 6 | Cleaning | Dates outside 25 Jan 2011 to 28 Feb 2014 | 0.000 | 0.000 | PASS |
| 7 | Cleaning | Customers with unknown gender | 2.000 | 2.000 | PASS |
| 8 | Cleaning | Customers with unknown city | 2.000 | 2.000 | PASS |
| 9 | Cleaning | Return flag that does not match the quantity sign | 0.000 | 0.000 | PASS |
| 10 | Cleaning | Clean net total equals raw net total without duplicates | 48611294.810 | 48611294.810 | PASS |
| 11 | Relationship | Transactions without a customer | 0.000 | 0.000 | PASS |
| 12 | Relationship | Transactions without a product | 0.000 | 0.000 | PASS |
| 13 | Relationship | Two-column product join keeps every row | 23040.000 | 23040.000 | PASS |
| 14 | Relationship | Returns without a matching sale (known issue) | 2.000 | 2.000 | PASS |
| 15 | Relationship | Returns dated before their sale | 0.000 | 0.000 | PASS |
| 16 | Relationship | Sales refunded more than once (known issue) | 104.000 | 104.000 | PASS |
| 17 | Amount | Rows where tax is not 10.5% of qty x rate | 0.000 | 0.000 | PASS |
| 18 | Amount | Rows where total is not qty x rate plus tax | 0.000 | 0.000 | PASS |
| 19 | Amount | Returns with a positive total, or sales with a negative one | 0.000 | 0.000 | PASS |
| 20 | Reconciliation | Net revenue equals gross sales plus returns | 48611294.810 | 48611294.810 | PASS |
| 21 | Reconciliation | Net revenue by category adds up to the total | 48611294.810 | 48611294.810 | PASS |
| 22 | Reconciliation | Net spend by customer adds up to the total | 48611294.810 | 48611294.810 | PASS |
| 23 | Reconciliation | Cohort sizes to 2013 add up to all buyers to 2013 | 5473.000 | 5473.000 | PASS |

**Answer:** All 23 tests pass. Tests 14 and 16 confirm the size of two known data issues, so their expected value is not 0.

### T2. Summary

**Database:** `retail_store_analytics` | **Tables:** `test_results`

**SQL query**

```sql
SELECT COUNT(*) AS tests, SUM(status = 'PASS') AS passed, SUM(status = 'FAIL') AS failed
FROM test_results;
```

**Result**

| tests | passed | failed |
|---|---|---|
| 23 | 23 | 0 |

**Answer:** 23 tests, 23 passed, 0 failed.

### T3. Chi-square test. H0: the category mix is the same in every store type.

**Database:** `retail_store_analytics` | **Tables:** `transactions`

Degrees of freedom = (4 - 1) x (6 - 1) = 15, critical value at 5% = 24.996

**SQL query**

```sql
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
```

**Result**

| chi_square | degrees_of_freedom | critical_value_5pct | decision |
|---|---|---|---|
| 8.676 | 15 | 24.996 | Fail to reject H0 |

**Answer:** Chi-square is 8.676 (p = 0.89), below the critical value. There is no evidence that the category mix differs between store types.

### T4. Welch t-test. H0: men and women spend the same on average per purchase (sales only).

**Database:** `retail_store_analytics` | **Tables:** `customer`, `transactions`

The samples are large, so the two-sided critical value at 5% is 1.960

**SQL query**

```sql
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
```

**Result**

| male_sales | male_mean | female_sales | female_mean | t_statistic | critical_value_5pct | decision |
|---|---|---|---|---|---|---|
| 10712 | 2604.14 | 10156 | 2612.85 | -0.32 | 1.960 | Fail to reject H0 |

**Answer:** The means are ₹2,604 for men and ₹2,613 for women (p = 0.75). There is no evidence of a difference in spend per purchase.
