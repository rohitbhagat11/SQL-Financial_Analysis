USE finance_db;


-- 1. What is the total income across all accounts?

SELECT 
    sum(abs(t.amount)) AS total_income
FROM transactions t
JOIN categories c 
ON t.category_id=c.category_id
WHERE c.transaction_type = "Income";


-- 2. What is the total amount of expenses across all accounts?

SELECT 
    sum(abs(t.amount)) AS total_expense
FROM transactions t
JOIN categories c 
ON t.category_id=c.category_id
WHERE c.transaction_type = "Expense";


-- 3. What is the net savings (total income minus total expenses)?

SELECT 
    round(sum(CASE WHEN c.transaction_type = "Income" THEN abs(t.amount) ELSE 0 END),2) 
    AS total_income,
	round(sum(CASE WHEN c.transaction_type = "Expense" THEN abs(t.amount) ELSE 0 END),2) 
    AS total_expense,
    (sum(CASE WHEN c.transaction_type = "Income" THEN abs(t.amount) ELSE 0 END) -
    sum(CASE WHEN c.transaction_type = "Expense" THEN abs(t.amount) ELSE 0 END)) AS net_savings
FROM transactions t
JOIN categories c  
ON t.category_id=c.category_id;


-- 4. What percentage of income is being saved (savings rate)?

SELECT 
ROUND(
     (sum(CASE WHEN c.transaction_type = "Income" THEN abs(t.amount) ELSE 0 END) -
	 sum(CASE WHEN c.transaction_type = "Expense" THEN abs(t.amount) ELSE 0 END))*100.0/
     NULLIF(sum(CASE WHEN c.transaction_type = "Income" THEN abs(t.amount) ELSE 0 END),0),2)
     AS saving_rate_per
FROM transactions t 
JOIN categories c 
ON t.category_id=c.category_id;


-- 5. What is the monthly cash flow (income vs expenses per month)?

SELECT 
    DATE_FORMAT(t.transaction_date, '%Y-%m') AS month_wise,
    ROUND(sum(CASE WHEN c.transaction_type = "Income" THEN abs(t.amount) ELSE 0 END),2) 
    AS income,
    ROUND(sum(CASE WHEN c.transaction_type = "Expense" THEN abs(t.amount) ELSE 0 END),2)
    AS expense,
    ROUND(sum(CASE WHEN c.transaction_type ="Income" THEN abs(t.amount) ELSE - abs(t.amount)
    END),2) AS net_cash_flow
FROM transactions t 
JOIN categories c 
ON t.category_id=c.category_id
GROUP BY month_wise
ORDER BY month_wise;


-- 6. How much income is coming from each income source/category?

SELECT 
	c.category_name AS income_source,
    sum(ABS(t.amount)) AS total_income
FROM transactions t 
JOIN categories c 
ON t.category_id=c.category_id
WHERE transaction_type = "Income"
GROUP BY income_source
ORDER BY total_income desc;


-- 7. How much is being spent in each expense category?

SELECT 
    c.category_name AS category,
    sum(ABS(t.amount)) AS total_expense
FROM transactions t 
JOIN categories c 
ON t.category_id=c.category_id
WHERE transaction_type = "Expense"
GROUP BY category
ORDER BY total_expense desc; 


-- 8. Which expense category has the highest total spending?

SELECT 
    c.category_name AS category,
    sum(ABS(t.amount)) AS total_spending
FROM transactions t 
JOIN categories c 
ON t.category_id=c.category_id 
WHERE c.transaction_type = "Expense"
GROUP BY category
ORDER BY total_spending desc 
LIMIT 1;   


-- 9. How does actual spending compare to the budgeted amount for each category?

WITH monthly AS(
SELECT 
    c.category_name ,
    DATE_FORMAT(t.transaction_date, '%Y-%m') AS month,
    sum(ABS(t.amount)) AS spend
FROM transactions t 
JOIN categories c 
ON t.category_id=c.category_id
WHERE c.transaction_type = "Expense"
GROUP BY c.category_name, month),

budget AS(
SELECT 
	category_name ,
    ROUND(AVG(spend),2) AS budget_amt
FROM monthly
GROUP BY category_name
),

latest_month AS(
SELECT max(month) AS m FROM monthly),

actual AS (
SELECT category_name, ROUND(spend,2) AS actual_amt FROM monthly, latest_month
WHERE monthly.month=latest_month.m)

SELECT b.category_name as category, b.budget_amt,
COALESCE(a.actual_amt,0) AS actual_amt,
(COALESCE(a.actual_amt,0) - b.budget_amt) AS variance
FROM budget b
LEFT JOIN actual a ON b.category_name=a.category_name
ORDER BY variance DESC;


-- 10. What is the average amount spent per day?

SELECT 
	ROUND(SUM(ABS(t.amount))*1.0/COUNT(DISTINCT t.transaction_date),2)
    AS avg_daily_spending
FROM transactions t 
JOIN categories c 
ON t.category_id=c.category_id
WHERE transaction_type="Expense";


-- 11. What is the trend of total spending month by month?

SELECT 
	DATE_FORMAT(t.transaction_date, '%Y-%m') AS month,
    SUM(abs(t.amount)) AS total_spent
FROM transactions t 
JOIN categories c 
ON t.category_id=c.category_id
WHERE transaction_type="Expense"
GROUP BY month
ORDER BY month;


-- 12. What is the running account balance after each transaction?

WITH top_account AS (
   SELECT account_id FROM transactions
   GROUP BY account_id
   ORDER BY COUNT(*) desc 
   LIMIT 1)

SELECT
    t.transaction_id, t.transaction_date, t.amount,
    (a.opening_balance + sum(t.amount) OVER ( 
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)) AS running_balance
FROM transactions t 
JOIN accounts a 
ON t.account_id=a.account_id
WHERE t.account_id=(SELECT account_id FROM top_account)
ORDER BY t.transaction_id, t.transaction_date


-- 13. Which expenses are recurring every month (subscriptions, bills, etc.)?

SELECT 
    c.category_name AS category,
    COUNT(DISTINCT(DATE_FORMAT(t.transaction_date, '%Y-%m'))) AS months_active,
    SUM(abs(t.amount)) AS total_spent,
    ROUND(AVG(abs(t.amount)),2) AS avg_spent
FROM transactions t
JOIN categories c 
ON c.category_id=t.category_id
WHERE c.transaction_type="Expense"
GROUP BY c.category_name
ORDER BY months_active desc, total_spent desc


-- 14. Is spending higher on weekends or on weekdays?

SELECT 
   CASE WHEN dayofweek(t.transaction_date) IN (1,7) THEN 'weekend' 
   ELSE 'weekday' END AS day_type,
   COUNT(*) AS num_transaction,
   sum(abs(t.amount)) AS total_spent,
   ROUND(avg(abs(t.amount)),2) AS avg_spent
FROM transactions t 
JOIN categories c 
On t.category_id=c.category_id
WHERE c.transaction_type='Expense'
GROUP BY day_type
ORDER BY total_spent desc;


-- 15. Which are the top 10 largest transactions overall?

SELECT
    t.transaction_id, t.transaction_date, a.account_name, c.category_name,
    abs(t.amount) AS amount
FROM transactions t 
JOIN accounts a ON t.account_id=a.account_id
JOIN categories c ON c.category_id=t.category_id
ORDER BY amount desc 
LIMIT 10;


-- 16. What is the current balance of each account?

SELECT 
    a.account_id, a.account_name, a.account_type,  a.opening_balance,
    (a.opening_balance + coalesce(sum(t.amount))) as current_balance
FROM accounts a 
JOIN transactions t 
ON a.account_id=t.account_id
GROUP BY  a.account_id, a.account_name, a.account_type,  a.opening_balance
ORDER BY current_balance desc;


-- 17. How much is income growing or shrinking month over month?

WITH monthly_income AS (
    SELECT DATE_FORMAT(t.transaction_date, '%Y-%m') AS month,
         sum(ABS(t.amount)) AS income
	FROM transactions t 
    JOIN categories c 
    ON t.category_id=c.category_id
    WHERE c.transaction_type="Income"
    GROUP BY month )
    
SELECT month, income,
   ROUND((income-LAG(income) OVER(order by month))*100/ 
    NULLIF(LAG(income) OVER (order by month),0),2) AS growth_rate_per
FROM monthly_income
ORDER BY month;


-- 18. How much are expenses growing or shrinking month over month?

WITH monthly_expense AS (
   SELECT DATE_FORMAT(t.transaction_date, '%Y-%m') AS month,
         sum(abs(t.amount)) AS expense
   FROM transactions t
   JOIN categories c 
   ON t.category_id=c.category_id
   WHERE c.transaction_type="Expense"
   GROUP BY month )
   
SELECT month, expense,
    ROUND((expense-LAG(expense) OVER( order by month))*100 /
    NULLIF(LAG(expense) OVER (order by month),0),2) AS growth_rate_per
FROM monthly_expense
ORDER BY month;
    

-- 19. What percentage does each category contribute to total spending?

WITH total AS (
SELECT 
    sum(abs(t.amount)) AS total_expense
FROM transactions t JOIN categories c 
ON t.category_id=c.category_id 
WHERE c.transaction_type="Expense" )

SELECT 
    c.category_name AS category,
    SUM(ABS(t.amount)) AS category_expense,
    ROUND((SUM(ABS(t.amount)) *100 / (SELECT  total_expense FROM total)),2) AS pct_contribution
FROM transactions t 
JOIN categories c ON t.category_id=c.category_id
WHERE c.transaction_type="Expense"
GROUP BY category
ORDER BY category_expense desc;


-- 20. What does the overall financial health dashboard look like (summary of key numbers)?

SELECT 
   sum(CASE WHEN c.transaction_type="Income" THEN abs(t.amount) ELSE 0 END) AS total_income,
   sum(CASE WHEN c.transaction_type="Expense" THEN abs(t.amount) ELSE 0 END) AS total_expense,
   (sum(CASE WHEN c.transaction_type="Income" THEN abs(t.amount) ELSE 0 END) -
      sum(CASE WHEN c.transaction_type="Expense" THEN abs(t.amount) ELSE 0 END)) AS net_savings,
   (sum(CASE WHEN c.transaction_type="Income" THEN abs(t.amount) ELSE 0 END) -
      sum(CASE WHEN c.transaction_type="Expense" THEN abs(t.amount) ELSE 0 END))
      *100/ NULLIF(sum(CASE WHEN c.transaction_type="Income" THEN abs(t.amount) ELSE 0 END),0) AS saving_rate_pct,
   COUNT(DISTINCT(t.transaction_id)) AS total_transactions,
   COUNT(DISTINCT(t.account_id)) AS active_accounts
FROM transactions t 
JOIN categories c ON t.category_id=c.category_id;
