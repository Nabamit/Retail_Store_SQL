# Analysis

[04_analysis.sql](04_analysis.sql) answers 26 questions on the clean tables. Q1 to Q16 are the client's numbered questions. Q17 to Q26 cover the key management questions and the advanced SQL topics.

## Definitions

- **Gross sales:** total amount of the sale rows, tax included.
- **Returns:** total amount of the return rows, which are negative in the data.
- **Net revenue:** gross sales plus the negative returns.
- **Today:** the last date in the data, 28 February 2014.

## Main findings

- Net revenue is **₹48.61 million**: gross sales of ₹54.45 million less ₹5.84 million of returns (10.7%).
- Revenue is flat: ₹14.74 million in 2011, ₹15.92 million in 2012 and ₹15.71 million in 2013.
- **e-Shop** is the largest channel with 41% of net revenue, and **Books** is the largest category with 26%.
- **104 sales were refunded more than once.** The extra refunds are worth ₹289,865.
- New buyers fell from 1,124 in 2011 Q2 to 52 in 2013 Q4, so revenue now depends on existing customers.
- 944 **At-risk** customers bring in 20% of net revenue but last bought about 440 days ago.
- Age, gender and store type make little difference to what people buy or spend.

## SQL techniques used

| Technique | Questions |
|---|---|
| Joins on two and three tables | Q7, Q9 to Q13, Q15, Q16, Q18 to Q20, Q22, Q25 |
| Common table expressions (CTE) | Q11 to Q13, Q16, Q17, Q19, Q21 to Q24, Q26 |
| Subtotals with `ROLLUP` | Q7, Q9, Q10, Q17, Q18 |
| Pivot with `CASE` | Q18 |
| Ranking with `RANK` and `ROW_NUMBER` | Q21, Q22 |
| Month-on-month change with `LAG` | Q23 |
| RFM scoring with `NTILE` | Q24 |
| Cohort analysis | Q26 |

### RFM segments in Q24

Each customer gets a score from 1 to 5 for recency (R), frequency (F) and money spent (M).

| Segment | Rule |
|---|---|
| Champions | R, F and M are all 4 or 5 |
| Loyal | R and F are 3 or more, and not a Champion |
| Recent, low frequency | R is 3 or more, F is 1 or 2 |
| At-risk | R is 1 or 2, F is 3 or more |
| Lost | R and F are 1 or 2 |

## Data preparation questions

### Q1. How many rows are in each table, and how many are return transactions?

**SQL used:** UNION ALL, conditional SUM  
**Answer:** The clean data has 5,647 customers, 23 product subcategories and 23,040 transactions. 2,164 of the transactions are returns.

| table_name | total_rows | return_rows |
|---|---|---|
| customer | 5647 | NULL |
| prod_cat_info | 23 | NULL |
| transactions | 23040 | 2164 |

### Q2. What time range does the data cover, in days, months and years?

**SQL used:** MIN / MAX, DATEDIFF, TIMESTAMPDIFF  
**Answer:** The data runs from 25 Jan 2011 to 28 Feb 2014: 1,131 days, which is 37 full months or 3 full years.

| first_date | last_date | days_covered | full_months | full_years |
|---|---|---|---|---|
| 2011-01-25 | 2014-02-28 | 1131 | 37 | 3 |

### Q3. Which category does the subcategory "DIY" belong to?

**SQL used:** Filter  
**Answer:** DIY belongs to Books.

| prod_cat | prod_subcat |
|---|---|
| Books | DIY |

## Business questions

### Q4. Which channel (store type) is used most often?

**SQL used:** GROUP BY, window SUM for the share  
**Answer:** e-Shop is used most, with 9,304 transactions (40.4%). That is about twice as many as any other channel.

| store_type | sales_count | return_count | all_transactions | pct_of_transactions |
|---|---|---|---|---|
| e-Shop | 8429 | 875 | 9304 | 40.4 |
| MBR | 4210 | 450 | 4660 | 20.2 |
| Flagship store | 4145 | 430 | 4575 | 19.9 |
| TeleShop | 4092 | 409 | 4501 | 19.5 |

### Q5a. How many male and female customers are there?

**SQL used:** GROUP BY, COALESCE for unknown values  
**Answer:** There are 2,892 male and 2,753 female customers. Gender is unknown for 2.

| gender | customers | pct_of_customers |
|---|---|---|
| M | 2892 | 51.2 |
| F | 2753 | 48.8 |
| Unknown | 2 | 0.0 |

### Q5b. Which city has the most customers?

**SQL used:** GROUP BY, COALESCE for unknown values  
**Answer:** City 3 has the most customers (595), but the ten cities are close in size: the smallest has 526.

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

### Q6a. Which subcategories are under Books?

**SQL used:** Filter  
**Answer:** Books has six subcategories: Comics, DIY, Fiction, Non-Fiction, Children and Academic.

| prod_sub_cat_code | prod_subcat |
|---|---|
| 3 | Comics |
| 6 | DIY |
| 7 | Fiction |
| 10 | Non-Fiction |
| 11 | Children |
| 12 | Academic |

### Q6b. What is the largest quantity ever ordered in one transaction?

**SQL used:** MAX, conditional SUM  
**Answer:** The largest quantity in one transaction is 5. It is common: 4,259 sales have it.

| max_quantity | sales_with_quantity_5 |
|---|---|
| 5 | 4259 |

### Q7. What is the net revenue from Electronics and Books?

**SQL used:** Two-column JOIN, ROLLUP  
**Answer:** Electronics and Books bring in ₹23.56 million net: ₹12.83 million from Books and ₹10.73 million from Electronics.

| prod_cat | net_revenue |
|---|---|
| Books | 12832592.63 |
| Electronics | 10730705.83 |
| Both categories | 23563298.46 |

### Q8. Which customers have more than 10 transactions, not counting returns?

**SQL used:** GROUP BY, HAVING  
**Answer:** Only 6 customers have more than 10 purchases, and each of them has exactly 11.

| cust_id | purchases | gross_spend |
|---|---|---|
| 274227 | 11 | 32481.48 |
| 270535 | 11 | 31969.86 |
| 272741 | 11 | 29264.82 |
| 266794 | 11 | 28117.83 |
| 270803 | 11 | 22162.99 |
| 273014 | 11 | 16802.63 |

### Q9. What is the revenue from Electronics and Clothing at Flagship stores?

**SQL used:** JOIN, two filters, ROLLUP  
**Answer:** Flagship stores earn ₹3.41 million net from these two categories: ₹2.22 million from Electronics and ₹1.19 million from Clothing.

| prod_cat | net_revenue |
|---|---|
| Clothing | 1194423.23 |
| Electronics | 2215136.04 |
| Both categories | 3409559.27 |

### Q10. How much do male customers spend on Electronics, by subcategory?

**SQL used:** Three-table JOIN, ROLLUP  
**Answer:** Male customers spend ₹5.71 million net on Electronics. Mobiles is the largest subcategory at ₹1.20 million, but the five are close.

| prod_subcat | net_revenue |
|---|---|
| Audio and video | 1138983.17 |
| Cameras | 1172702.25 |
| Computers | 1091417.34 |
| Mobiles | 1197531.60 |
| Personal Appliances | 1110717.27 |
| All Electronics | 5711351.62 |

### Q11. What share of sales and of returns comes from each of the top 5 subcategories by sales?

**SQL used:** Two CTEs, window SUM, LIMIT  
**Answer:** Mobiles sells the most (4.61% of gross sales). Footwear Kids is the only one of the five with a larger share of returns (4.86%) than of sales (4.46%).

| prod_cat | prod_subcat | gross_sales | pct_of_sales | pct_of_returns |
|---|---|---|---|---|
| Electronics | Mobiles | 2508648.35 | 4.61 | 4.36 |
| Books | Fiction | 2492901.00 | 4.58 | 4.46 |
| Books | Children | 2474657.45 | 4.54 | 4.50 |
| Footwear | Kids | 2428845.25 | 4.46 | 4.86 |
| Home and kitchen | Tools | 2393433.32 | 4.40 | 4.16 |

### Q12. What is the net revenue from customers aged 25 to 35 in the last 30 days of data?

**SQL used:** CTE for the last date, date arithmetic  
**Answer:** Customers aged 25 to 35 bring in ₹385,940 net in the last 30 days. Sales stop on 20 Feb 2014 and only returns follow, so a full 30 days would be higher.

| from_date | to_date | customers | net_revenue |
|---|---|---|---|
| 2014-01-30 | 2014-02-28 | 177 | 385940.04 |

### Q13. Which category has the highest value of returns in the last 3 months of data?

**SQL used:** CTE, date filter, JOIN  
**Answer:** Books has the highest value of returns in the last 3 months: ₹134,409. Books is also the category that sells the most.

| prod_cat | return_rows | returned_value |
|---|---|---|
| Books | 48 | 134408.89 |
| Home and kitchen | 34 | 104337.42 |
| Clothing | 33 | 90337.07 |
| Electronics | 30 | 86669.57 |
| Footwear | 24 | 62289.96 |
| Bags | 13 | 28657.07 |

### Q14. Which store type sells the most by value and by quantity?

**SQL used:** Conditional SUM  
**Answer:** e-Shop leads on both measures: ₹22.19 million gross sales and 25,435 items sold.

| store_type | gross_sales | quantity_sold | net_revenue | net_quantity |
|---|---|---|---|---|
| e-Shop | 22185609.88 | 25435 | 19842623.13 | 22790 |
| MBR | 10908536.80 | 12581 | 9674941.32 | 11195 |
| Flagship store | 10906619.62 | 12460 | 9721596.63 | 11142 |
| TeleShop | 10453118.78 | 12225 | 9372133.75 | 10993 |

### Q15. Which categories have an average revenue per transaction above the overall average?

**SQL used:** HAVING with a subquery  
**Answer:** Electronics (₹2,192), Books (₹2,115) and Clothing (₹2,112) are above the overall average of ₹2,110. Only Electronics is clearly above it.

| prod_cat | avg_revenue | overall_avg |
|---|---|---|
| Electronics | 2192.18 | 2109.87 |
| Books | 2115.49 | 2109.87 |
| Clothing | 2111.87 | 2109.87 |

### Q16. What is the average and total revenue by subcategory for the top 5 categories by quantity sold?

**SQL used:** CTE with LIMIT, JOIN, GROUP BY  
**Answer:** The top five categories by quantity are Books, Electronics, Home and kitchen, Footwear and Clothing. Mobiles has the highest total revenue (₹2.25 million); Audio and video has the highest average (₹2,248).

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

## Key management questions

### Q17. What are gross sales, returns and net revenue, in total and by year?

**SQL used:** CTE, ROLLUP  
**Answer:** Gross sales are ₹54.45 million, returns ₹5.84 million (10.7% of gross) and net revenue ₹48.61 million. Net revenue rose 8.0% in 2012 and fell 1.3% in 2013. 2011 starts on 25 January and 2014 covers only two months.

| sales_year | gross_sales | returns_value | net_revenue | returns_pct_of_gross |
|---|---|---|---|---|
| 2011 | 16543508.61 | -1800094.73 | 14743413.88 | 10.9 |
| 2012 | 17807610.93 | -1889354.42 | 15918256.51 | 10.6 |
| 2013 | 17570548.65 | -1856566.86 | 15713981.79 | 10.6 |
| 2014 | 2532216.90 | -296574.27 | 2235642.63 | 11.7 |
| Total | 54453885.07 | -5842590.26 | 48611294.81 | 10.7 |

### Q18. How much net revenue does each category bring in through each channel?

**SQL used:** Pivot with CASE, ROLLUP, GROUPING  
**Answer:** e-Shop is the largest channel in every category and brings in ₹19.84 million (41% of net revenue). Books is the largest category in every channel.

| prod_cat | e_shop | mbr | flagship | teleshop | net_revenue |
|---|---|---|---|---|---|
| Books | 5297161 | 2496039 | 2493678 | 2545714 | 12832593 |
| Electronics | 4429143 | 2107970 | 2215136 | 1978457 | 10730706 |
| Home and kitchen | 3327977 | 1822404 | 1713004 | 1581227 | 8444612 |
| Clothing | 2527194 | 1287686 | 1194423 | 1241834 | 6251137 |
| Footwear | 2643215 | 1112164 | 1234807 | 1235719 | 6225905 |
| Bags | 1617933 | 848679 | 870549 | 789181 | 4126342 |
| All categories | 19842623 | 9674941 | 9721597 | 9372134 | 48611295 |

### Q19. Which age groups do the customers belong to, and how much does each group spend?

**SQL used:** CTEs, LEFT JOIN, CASE bands  
**Answer:** Customers were 21 to 44 years old at the end of the data. The 25-35 group is the largest (48.0%), but all groups spend about the same per customer, ₹8,500 to ₹8,700.

| age_group | youngest | oldest | customers | pct_of_customers | net_revenue | net_spend_per_customer |
|---|---|---|---|---|---|---|
| Under 25 | 21 | 24 | 944 | 16.7 | 8049448.75 | 8526.96 |
| 25-35 | 25 | 35 | 2710 | 48.0 | 23264613.65 | 8584.73 |
| Over 35 | 36 | 44 | 1993 | 35.3 | 17297232.42 | 8678.99 |

### Q20. Who are the 10 most valuable customers by net spend?

**SQL used:** JOIN, GROUP BY, LIMIT  
**Answer:** Customer 271834 is the most valuable, with ₹41,510 net spend. The rest of the top 10 are between ₹30,512 and ₹35,862.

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

### Q21. Which sales were refunded more than once, and what did the extra refunds cost?

**SQL used:** ROW_NUMBER  
**Answer:** 104 sales were refunded in full more than once, on different dates. The 105 extra refunds are worth ₹289,865, or 5.0% of all returns. They may be real double refunds or a recording error, so the client should check them.

| sales_refunded_again | extra_refund_rows | extra_refund_value | pct_of_all_returns |
|---|---|---|---|
| 104 | 105 | 289864.71 | 5.0 |

## Advanced analysis

### Q22. Who are the top 3 customers by net spend in each city? (RANK)

**SQL used:** RANK with PARTITION BY  
**Answer:** The list gives the three best customers in each of the 10 cities. The leaders spend between ₹27,675 (city 1) and ₹41,510 (city 9).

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

### Q23. How does net revenue change from month to month? (LAG)

**SQL used:** LAG  
**Answer:** Monthly net revenue moves between about ₹1.09 and ₹1.50 million with no lasting trend, leaving aside January 2011, which is a partial month. The 51% drop in February 2014 is mostly missing data: the last sale is on 20 February.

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

### Q24. Which RFM segments should marketing target? (NTILE)

**SQL used:** NTILE, CTEs, CASE segments  
**Answer:** Target the At-risk group first: 944 customers who made 4.5 purchases on average and bring in 20.0% of net revenue, but last bought about 440 days ago. Champions are 16.5% of customers and 29.5% of net revenue, so they are the group to keep.

Each score runs from 1 (worst) to 5 (best). customer_id breaks ties, so the result is repeatable.

| segment | customers | pct_of_customers | avg_recency_days | avg_purchases | avg_net_spend | pct_of_net_revenue |
|---|---|---|---|---|---|---|
| Champions | 906 | 16.5 | 73 | 6.1 | 15814.32 | 29.5 |
| At-risk | 944 | 17.1 | 440 | 4.5 | 10311.95 | 20.0 |
| Loyal | 1453 | 26.4 | 143 | 4.5 | 9588.96 | 28.7 |
| Recent, low frequency | 944 | 17.1 | 137 | 2.3 | 5146.16 | 10.0 |
| Lost | 1259 | 22.9 | 586 | 2.0 | 4573.72 | 11.8 |

### Q25. Where are return rates highest, by category?

**SQL used:** Conditional SUM, ratios  
**Answer:** Bags has the highest return rate (11.6% of sales) and Electronics the lowest (9.1%). The other four categories are all at 10.6%.

| prod_cat | sales_count | return_count | return_rate_pct | returned_value_pct |
|---|---|---|---|---|
| Bags | 1789 | 208 | 11.6 | 11.9 |
| Clothing | 2676 | 284 | 10.6 | 11.6 |
| Footwear | 2708 | 288 | 10.6 | 10.7 |
| Books | 5486 | 580 | 10.6 | 10.8 |
| Home and kitchen | 3732 | 394 | 10.6 | 11.0 |
| Electronics | 4485 | 410 | 9.1 | 9.4 |

### Q26. Do customers come back? Cohorts by first purchase quarter

**SQL used:** Cohorts with window MIN, conditional SUM  
**Answer:** Yes. In most cohorts, about a quarter of the customers buy again in any later quarter, even two years on. But new buyers fall from 1,124 in 2011 Q2 to 52 in 2013 Q4. Early cohorts also include people who were already customers before the data starts.

Each column is the share of the cohort that bought again N quarters after the first one. NULL means that quarter is outside the data. 2014 Q1 is incomplete, so it is left out.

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

Next step: [Testing](../testing/test.md)
