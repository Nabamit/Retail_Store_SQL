# Datasets

The project uses three related CSV files from a retail shop that sells in stores, by phone and online. All files are small (about 1.6 MB together), so they are stored in this folder.

| File | Rows | Columns | One row is |
|---|---|---|---|
| [Customer.csv](Customer.csv) | 5,647 | 4 | One customer |
| [Transactions.csv](Transactions.csv) | 23,053 | 10 | One sale or one return |
| [prod_cat_info.csv](prod_cat_info.csv) | 23 | 4 | One product subcategory |

Source: the Retail Shop Case Study dataset ([Kaggle page](https://www.kaggle.com/datasets/amark720/retail-shop-case-study-dataset), [public mirror](https://github.com/mrinalcs/sql-retail-data-analysis)).

## How the tables connect

- `Transactions.cust_id` points to `Customer.customer_Id`.
- `Transactions.prod_cat_code` and `prod_subcat_code` together point to `prod_cat_info.prod_cat_code` and `prod_sub_cat_code`. Both columns are needed: joining on the subcategory code alone turns 23,053 rows into 57,166.

## 1. Customer.csv

First 5 rows:

| customer_Id | DOB | Gender | city_code |
|---|---|---|---|
| 268408 | 02-01-1970 | M | 4 |
| 269696 | 07-01-1970 | F | 8 |
| 268159 | 08-01-1970 | F | 8 |
| 270181 | 10-01-1970 | F | 2 |
| 268073 | 11-01-1970 | M | 1 |

| Column | Meaning | Example |
|---|---|---|
| `customer_Id` | Unique customer number | `268408` |
| `DOB` | Date of birth, dd-mm-yyyy | `02-01-1970` is 2 January 1970 |
| `Gender` | `M` or `F` | `M` is male |
| `city_code` | City number from 1 to 10. The city names are not given | `4` is city 4 |

What the data shows:

- 2,892 men, 2,753 women and 2 customers with no gender.
- 2 customers have no city code. City 3 has the most customers (595).
- Customers were 21 to 44 years old on 28 February 2014, with a median age of 32.
- There are no duplicate customers.
- 5,506 of the customers have at least one purchase. The other 141 have none.

## 2. Transactions.csv

First 5 rows:

| transaction_id | cust_id | tran_date | prod_subcat_code | prod_cat_code | Qty | Rate | Tax | total_amt | Store_type |
|---|---|---|---|---|---|---|---|---|---|
| 80712190438 | 270351 | 28-02-2014 | 1 | 1 | -5 | -772 | 405.3 | -4265.3 | e-Shop |
| 29258453508 | 270384 | 27-02-2014 | 5 | 3 | -5 | -1497 | 785.925 | -8270.925 | e-Shop |
| 51750724947 | 273420 | 24-02-2014 | 6 | 5 | -2 | -791 | 166.11 | -1748.11 | TeleShop |
| 93274880719 | 271509 | 24-02-2014 | 11 | 6 | -3 | -1363 | 429.345 | -4518.345 | e-Shop |
| 51750724947 | 273420 | 23-02-2014 | 6 | 5 | -2 | -791 | 166.11 | -1748.11 | TeleShop |

| Column | Meaning | Example |
|---|---|---|
| `transaction_id` | Transaction number. A return uses the same number as its sale | `51750724947` appears on several rows |
| `cust_id` | Customer who bought or returned | `273420` |
| `tran_date` | Date of the sale or return, day first, in two formats | `28-02-2014` and `9/2/2014` (9 February 2014) |
| `prod_subcat_code` | Product subcategory code | `6` with category 5 is DIY |
| `prod_cat_code` | Product category code | `5` is Books |
| `Qty` | Number of items, from 1 to 5. Negative for a return | `-2` means 2 items returned |
| `Rate` | Price of one item. Negative for a return | `-791` |
| `Tax` | 10.5% of `Qty` × `Rate`, always positive | 0.105 × 2 × 791 = `166.11` |
| `total_amt` | `Qty` × `Rate` plus tax. Negative for a return | 1,582 + 166.11 gives `-1748.11` for the return |
| `Store_type` | Sales channel | `e-Shop`, `MBR`, `Flagship store` or `TeleShop` |

What the data shows:

- The dates run from 25 January 2011 to 28 February 2014.
- 20,876 rows are sales and 2,177 are returns.
- 13 rows are exact duplicates. All of them are returns.
- No values are missing.
- 104 sales are refunded in full two or three times, on different dates.
- 2 returns have no sale in the data.
- The last sale is on 20 February 2014. Only returns appear after that.

## 3. prod_cat_info.csv

First 5 rows:

| prod_cat_code | prod_cat | prod_sub_cat_code | prod_subcat |
|---|---|---|---|
| 1 | Clothing | 4 | Mens |
| 1 | Clothing | 1 | Women |
| 1 | Clothing | 3 | Kids |
| 2 | Footwear | 1 | Mens |
| 2 | Footwear | 3 | Women |

| Column | Meaning | Example |
|---|---|---|
| `prod_cat_code` | Category code, 1 to 6 | `1` |
| `prod_cat` | Category name | `Clothing` |
| `prod_sub_cat_code` | Subcategory code. It repeats across categories | `4` is Mens in Clothing, but Mobiles in Electronics |
| `prod_subcat` | Subcategory name | `Mens` |

The categories and their subcategories:

| Category | Subcategories |
|---|---|
| Clothing | Mens, Women, Kids |
| Footwear | Mens, Women, Kids |
| Electronics | Mobiles, Computers, Personal Appliances, Cameras, Audio and video |
| Bags | Mens, Women |
| Books | Fiction, Academic, Non-Fiction, Children, Comics, DIY |
| Home and kitchen | Furnishing, Kitchen, Bath, Tools |

There are no missing values and no duplicates. A column-by-column profile of the raw files is in [DATA_PROFILE.md](../DATA_PROFILE.md).

Next step: [Cleaning](../cleaning/cleaning.md)
