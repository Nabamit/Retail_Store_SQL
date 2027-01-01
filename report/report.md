# Report

[Retail_Store_Analytics_Report.pdf](Retail_Store_Analytics_Report.pdf) is the client report. Every page has a border and a page number.

[Retail_Store_Analytics_Report.md](Retail_Store_Analytics_Report.md) is the same report in Markdown, so it can be read directly on GitHub.

| Section | What it contains |
|---|---|
| Summary | The database, the key findings and the recommendations, on one page |
| Contents | A clickable list of all questions |
| Data and cleaning | What was found in the raw data, what was done, and how the numbers are defined |
| Data preparation questions | Q1 to Q3 |
| Business questions | Q4 to Q16 |
| Key management questions | Q17 to Q21: revenue by year, channel and category, age groups, best customers, repeated refunds |
| Advanced analysis | Q22 to Q26: customer ranking, monthly change, RFM segments, return rates, cohorts |
| Testing | The 23 data tests and 2 statistical tests |

Each question shows:

1. the question
2. the database and the tables used
3. the SQL query
4. the result from MySQL
5. the answer in plain words

## Recommendations in the report

1. **Check the repeated refunds.** Review the 104 sales in Q21, and block a second full refund on the same transaction.
2. **Win back the At-risk customers.** They already buy often and are worth about ₹10,300 each.
3. **Bring in new customers.** New buyers have fallen in every quarter since mid-2011.
4. **Protect e-Shop, but keep the other channels.** The other three together still bring in 59% of net revenue.
5. **Reduce returns, starting with Bags.** One percentage point fewer returns is worth about ₹0.54 million over the period.
6. **Target by buying behaviour, not by age or gender.** Spend per customer is almost the same in every group.

Back to the [project README](../README.md)
