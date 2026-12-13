# Finance Analysis using SQL 

A SQL project that analyses personal finance data stored in a relational database called `finance_db`. It answers **20 business KPI questions** about income, expenses, savings, budgets, spending behaviour and account balances, and ends with a summary view of overall financial health.

## Objective

To use SQL to turn raw transaction data into clear financial insights, such as:
- How much is earned, spent and saved
- Where the money goes and whether spending stays within budget
- How income and expenses change from month to month
- What each account's balance looks like

## Tools Used

- SQL ([MySQL])
- [MySQL Workbench]

## Database

The `finance_db` database stores transactions along with account, category and budget details.

| Table | Purpose |
|-------|---------|
| [transactions] | Every income and expense entry with date, amount and category |
| [accounts] | Bank/cash accounts and their balances |
| [categories] | Income and expense categories |
| [budgets] | Budgeted amount for each category |

## KPI Questions Answered

### 1. Income, Expenses and Savings
1. What is the total income across all accounts?
2. What is the total amount of expenses across all accounts?
3. What is the net savings (total income minus total expenses)?
4. What percentage of income is being saved (savings rate)?

### 2. Cash Flow and Monthly Trends
5. What is the monthly cash flow (income vs expenses per month)?
11. What is the trend of total spending month by month?
17. How much is income growing or shrinking month over month?
18. How much are expenses growing or shrinking month over month?

### 3. Category Analysis
6. How much income is coming from each income source/category?
7. How much is being spent in each expense category?
8. Which expense category has the highest total spending?
19. What percentage does each category contribute to total spending?

### 4. Budget Tracking
9. How does actual spending compare to the budgeted amount for each category?

### 5. Spending Behaviour
10. What is the average amount spent per day?
13. Which expenses are recurring every month (subscriptions, bills, etc.)?
14. Is spending higher on weekends or on weekdays?
15. Which are the top 10 largest transactions overall?

### 6. Account Analysis
12. What is the running account balance after each transaction?
16. What is the current balance of each account?

### 7. Financial Health Summary
20. What does the overall financial health dashboard look like (summary of key numbers)?

## SQL Concepts Used

- Aggregate functions: `SUM`, `AVG`, `COUNT`
- Grouping and filtering: `GROUP BY`, `HAVING`, `WHERE`
- Joins across transaction, account, category and budget tables
- Window functions for running balances and month-over-month growth (`SUM() OVER`, `LAG`)
- Date functions for monthly trends and weekday vs weekend analysis
- `CASE` statements, CTEs and subqueries for savings rate, contribution % and summary metrics




## How to Run

1. Create the database: run `database/finance_db.sql` in your SQL tool.
2. Open `queries/kpi_queries.sql`.
3. Run each query to get the answer to the matching KPI question (numbered 1 to 20).

## Key Findings

- Total income, total expenses and savings rate
- The highest-spending category
- Categories that went over budget
- Months where expenses exceeded income

## Author

Rohit Bhagat
