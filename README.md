# Retail Store Analytics with SQL

This project cleans and analyses the sales data of a retailer with four channels: e-Shop, MBR, Flagship stores and TeleShop. It answers 26 business questions in MySQL 8.0 about sales, returns, products and customers.

## Datasets

The data has three related tables: 5,647 customers, 23,053 sales and returns from January 2011 to February 2014, and 23 product subcategories in 6 categories.

| Dataset | Rows | Content |
|---|---|---|
| [Customer.csv](data/Customer.csv) | 5,647 | Date of birth, gender and city of each customer |
| [Transactions.csv](data/Transactions.csv) | 23,053 | Date, product, quantity, amount and channel of each sale or return |
| [prod_cat_info.csv](data/prod_cat_info.csv) | 23 | Names of the product categories and subcategories |

Sample rows and an explanation of every column: [data/dataset.md](data/dataset.md)

## Main findings

- Net revenue is **₹48.61 million**: gross sales of ₹54.45 million less ₹5.84 million of returns (10.7%).
- Revenue is flat: ₹14.74 million in 2011, ₹15.92 million in 2012 and ₹15.71 million in 2013.
- **e-Shop** is the largest channel with 41% of net revenue, and **Books** is the largest category with 26%.
- **104 sales were refunded more than once.** The extra refunds are worth ₹289,865.
- New buyers fell from 1,124 in 2011 Q2 to 52 in 2013 Q4, so revenue now depends on existing customers.
- 944 **At-risk** customers bring in 20% of net revenue but last bought about 440 days ago.
- Age, gender and store type make little difference to what people buy or spend.

## Project structure

```
Retail_Store_SQL/
├── data/
│   ├── Customer.csv
│   ├── Transactions.csv
│   ├── prod_cat_info.csv
│   └── dataset.md
├── cleaning/
│   ├── 01_schema.sql
│   ├── 02_clean.sql
│   └── cleaning.md
├── analysis/
│   ├── 04_analysis.sql
│   └── analysis.md
├── testing/
│   ├── 03_tests.sql
│   └── test.md
├── report/
│   ├── Retail_Store_Analytics_Report.pdf
│   ├── Retail_Store_Analytics_Report.md
│   └── report.md
├── DATA_PROFILE.md
├── LICENSE
└── README.md
```

## Project steps

### 1. Cleaning

The CSV files are loaded as text, investigated and turned into clean tables. Two date formats become one, 13 duplicate rows are removed, returns are marked, and keys connect the tables.

- Queries: [01_schema.sql](cleaning/01_schema.sql), [02_clean.sql](cleaning/02_clean.sql)
- Details: [cleaning.md](cleaning/cleaning.md)

### 2. Analysis

26 questions are answered with joins, CTEs, window functions, RFM segments and cohorts.

- Queries: [04_analysis.sql](analysis/04_analysis.sql)
- Questions, results and answers: [analysis.md](analysis/analysis.md)

### 3. Testing

23 data tests check the row counts, cleaning, relationships, amounts and totals. All 23 pass. Two statistical tests compare the channels and the spend of men and women.

- Queries: [03_tests.sql](testing/03_tests.sql)
- Results: [test.md](testing/test.md)

### 4. Report

The PDF report shows each question with its database, SQL query, result and answer.

- Report: [Retail_Store_Analytics_Report.pdf](report/Retail_Store_Analytics_Report.pdf)
- Same report in Markdown: [Retail_Store_Analytics_Report.md](report/Retail_Store_Analytics_Report.md)
- What is inside: [report.md](report/report.md)

## Recommendations

1. **Check the repeated refunds.** Review the 104 sales in Q21, and block a second full refund on the same transaction.
2. **Win back the At-risk customers.** They already buy often and are worth about ₹10,300 each.
3. **Bring in new customers.** New buyers have fallen in every quarter since mid-2011.
4. **Protect e-Shop, but keep the other channels.** The other three together still bring in 59% of net revenue.
5. **Reduce returns, starting with Bags.** One percentage point fewer returns is worth about ₹0.54 million over the period.
6. **Target by buying behaviour, not by age or gender.** Spend per customer is almost the same in every group.

## Run the project

You need MySQL 8.0 with `local_infile` turned on. Open the MySQL client in the project folder:

```
mysql --local-infile=1 -u your_user -p
```

Then run the files in the order of their numbers. They create the database `retail_store_analytics`.

```sql
SOURCE cleaning/01_schema.sql;
SOURCE cleaning/02_clean.sql;
SOURCE testing/03_tests.sql;
SOURCE analysis/04_analysis.sql;
```

## Author

Nabamit Dutta ([GitHub](https://github.com/Nabamit))
