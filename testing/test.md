# Testing

[03_tests.sql](03_tests.sql) checks the clean data and the analysis numbers. Each data test saves its expected value, actual value and PASS or FAIL in the table `test_results`.

**Result: 23 tests, 23 passed, 0 failed.**

| Area | Tests | What is checked |
|---|---|---|
| Row count | 1 to 4 | The right number of rows was loaded and kept |
| Cleaning | 5 to 10 | No duplicates left, dates in range, return flag correct, total unchanged by the cleaning |
| Relationship | 11 to 16 | Every transaction has a customer and a product, and returns match sales |
| Amount | 17 to 19 | Tax and total follow their formulas on every row |
| Reconciliation | 20 to 23 | The analysis totals add up to the full data |

## All results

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

Tests 14 and 16 describe known issues in the source data. Their expected value is the number of cases found, not 0.

To check that the tests can fail, three rows were damaged on purpose: one duplicated, one with the wrong tax and one with the wrong return flag. 9 of the 23 tests then failed. The clean tables were rebuilt afterwards and all tests passed again.

## Statistical tests

### Chi-square test: do the store types sell the same category mix?

| chi_square | degrees_of_freedom | critical_value_5pct | decision |
|---|---|---|---|
| 8.676 | 15 | 24.996 | Fail to reject H0 |

H0 is not rejected (p = 0.89). There is no evidence that the category mix differs between store types.

### Welch t-test: do men and women spend the same per purchase?

| male_sales | male_mean | female_sales | female_mean | t_statistic | critical_value_5pct | decision |
|---|---|---|---|---|---|---|
| 10712 | 2604.14 | 10156 | 2612.85 | -0.32 | 1.960 | Fail to reject H0 |

H0 is not rejected (p = 0.75). There is no evidence of a difference in spend per purchase.

The test statistics come from SQL. The p-values were calculated from them in Python.

Next step: [Report](../report/report.md)
