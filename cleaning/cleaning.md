# Data cleaning

| File | What it does |
|---|---|
| [01_schema.sql](01_schema.sql) | Creates the database `retail_store_analytics` and loads the three CSV files into staging tables |
| [02_clean.sql](02_clean.sql) | Investigates the raw data (Part A), then builds the clean tables (Part B) |

## Step 1. Load the raw data

Every staging column is text. No row can fail on load, and the original values can still be checked afterwards.

| Staging table | Rows loaded |
|---|---|
| `stg_customer` | 5,647 |
| `stg_transactions` | 23,053 |
| `stg_prod_cat_info` | 23 |

## Step 2. Investigate

Part A of `02_clean.sql` only reads the data.

| Query | Question | Finding |
|---|---|---|
| A1, A2 | Are values missing? | 2 customers have no gender and 2 others have no city. Nothing else is missing |
| A3 | Which date formats are used? | 13,929 rows use dd-mm-yyyy and 9,124 use d/m/yyyy |
| A4 | Is d/m/yyyy really day first? | Yes. Read day first, no return comes before its sale. Read month first, 552 do |
| A5 | Are there duplicates? | 13 extra rows, all of them returns |
| A6 | Are the signs consistent? | Yes. Quantity, rate and total are all negative on returns, and tax is always positive |
| A7 | Is `transaction_id` unique? | No. 2,057 numbers have a sale and at least one return, and 104 of them have two or three returns |
| A8 | Are the category values clean? | Yes. Four store types, no spelling variants and no extra spaces |
| A9 | Which columns can be keys? | `customer_id` is unique. Products need category and subcategory code together |
| A10 | What does a one-column product join do? | It turns 23,053 rows into 57,166. The two-column join keeps all rows |

## Step 3. Clean

| Table | Change | Why |
|---|---|---|
| `customer` | `dob` stored as a date | Ages can be calculated |
| `customer` | Blank gender and city stored as NULL | Unknown values stay visible, and no customer is lost |
| `prod_cat_info` | Primary key on both codes | The subcategory code repeats across categories |
| `transactions` | Both date formats turned into one date type | Dates can be sorted and filtered |
| `transactions` | 13 exact duplicate rows removed | They would count the same return twice |
| `transactions` | Numbers stored as integers and decimals | Exact sums. Amounts keep the 3 decimals of the source |
| `transactions` | `is_return` column added | Sales and returns are easy to separate |
| `transactions` | New primary key `tran_key` | `transaction_id` is not unique |
| `transactions` | Foreign keys, checks and indexes added | The database refuses unknown customers, unknown products and a quantity of 0 |

## Result

| Table | Raw rows | Clean rows |
|---|---|---|
| `customer` | 5,647 | 5,647 |
| `prod_cat_info` | 23 | 23 |
| `transactions` | 23,053 | 23,040 |

## Kept on purpose

- **Repeated refunds.** 104 sales have two or three full refunds on different dates. They are not exact duplicates, so they may be real. They stay in the data and are measured in Q21 of the analysis.
- **Returns without a sale.** 2 returns have no matching sale. They stay in the data.

Next step: [Analysis](../analysis/analysis.md)
