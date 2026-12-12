-- Bank Customer Churn Analysis | DuckDB SQL
-- Run in Google Colab / Kaggle:  pip install duckdb ; duckdb.sql(open("sql/churn_analysis.sql").read())
-- Run from the repo's root folder, so the path data/Bank_Churn.csv resolves.
-- Exited = 1 means the customer left the bank.

CREATE OR REPLACE VIEW bank AS
SELECT *,
       CASE WHEN Age < 30 THEN 'Under 30'
            WHEN Age < 40 THEN '30-39'
            WHEN Age < 50 THEN '40-49'
            WHEN Age < 60 THEN '50-59'
            ELSE '60 and Over' END                              AS age_group,
       CASE WHEN Age < 30 THEN 1 WHEN Age < 40 THEN 2 WHEN Age < 50 THEN 3
            WHEN Age < 60 THEN 4 ELSE 5 END                      AS age_group_order,
       CASE WHEN Balance = 0 THEN 'Zero' ELSE 'Positive' END    AS balance_type,
       CASE WHEN IsActiveMember = 1 THEN 'Active' ELSE 'Inactive' END AS member_status
FROM read_csv_auto('data/Bank_Churn.csv');

-- Q1. Data quality: row count, duplicate customers, missing values, zero balances
SELECT COUNT(*)                                   AS rows,
       COUNT(*) - COUNT(DISTINCT CustomerId)      AS duplicate_customers,
       SUM(CASE WHEN CreditScore IS NULL OR Geography IS NULL OR Gender IS NULL
                  OR Age IS NULL OR Balance IS NULL THEN 1 ELSE 0 END) AS rows_with_nulls,
       SUM(CASE WHEN Balance = 0 THEN 1 ELSE 0 END) AS zero_balance_customers
FROM bank;

-- Q2. Overall churn rate
SELECT COUNT(*) AS customers, SUM(Exited) AS churned,
       ROUND(100.0 * SUM(Exited) / COUNT(*), 2) AS churn_rate_pct
FROM bank;

-- Q3. Churn rate by country (compare rates, not counts: the countries differ in size)
SELECT Geography, COUNT(*) AS customers, SUM(Exited) AS churned,
       ROUND(100.0 * SUM(Exited) / COUNT(*), 2) AS churn_rate_pct
FROM bank
GROUP BY Geography
ORDER BY churn_rate_pct DESC;

-- Q4. How do the countries differ? (balance, age, products, activity)
SELECT Geography,
       ROUND(AVG(Balance), 0)                       AS avg_balance,
       ROUND(AVG(Age), 1)                           AS avg_age,
       ROUND(AVG(NumOfProducts), 2)                 AS avg_products,
       ROUND(100.0 * AVG(IsActiveMember), 1)        AS active_pct
FROM bank
GROUP BY Geography;

-- Q5. Zero-balance accounts per country, and average balance of the rest
SELECT Geography, COUNT(*) AS customers,
       SUM(CASE WHEN Balance = 0 THEN 1 ELSE 0 END) AS zero_balance,
       ROUND(100.0 * SUM(CASE WHEN Balance = 0 THEN 1 ELSE 0 END) / COUNT(*), 1) AS zero_balance_pct,
       ROUND(AVG(CASE WHEN Balance > 0 THEN Balance END), 0) AS avg_positive_balance
FROM bank
GROUP BY Geography;

-- Q6. Churn by country and balance type (does the zero-balance pattern explain Germany?)
SELECT Geography, balance_type, COUNT(*) AS customers,
       ROUND(100.0 * SUM(Exited) / COUNT(*), 2) AS churn_rate_pct
FROM bank
GROUP BY Geography, balance_type
ORDER BY Geography, balance_type;

-- Q7. Churn by age group, and each group's share of all churn
SELECT age_group, COUNT(*) AS customers, SUM(Exited) AS churned,
       ROUND(100.0 * SUM(Exited) / COUNT(*), 2) AS churn_rate_pct,
       ROUND(100.0 * SUM(SUM(Exited)) OVER (PARTITION BY age_group)
                   / SUM(SUM(Exited)) OVER (), 1)    AS share_of_all_churn_pct
FROM bank
GROUP BY age_group, age_group_order
ORDER BY age_group_order;

-- Q8. Churn by age group and country
SELECT age_group, Geography, COUNT(*) AS customers,
       ROUND(100.0 * SUM(Exited) / COUNT(*), 2) AS churn_rate_pct
FROM bank
GROUP BY age_group, age_group_order, Geography
ORDER BY Geography, age_group_order;

-- Q9. Churn by member status, overall and by country
SELECT member_status, Geography, COUNT(*) AS customers,
       ROUND(100.0 * SUM(Exited) / COUNT(*), 2) AS churn_rate_pct
FROM bank
GROUP BY member_status, Geography
ORDER BY Geography, member_status;

SELECT member_status, COUNT(*) AS customers, SUM(Exited) AS churned,
       ROUND(100.0 * SUM(Exited) / COUNT(*), 2) AS churn_rate_pct
FROM bank
GROUP BY member_status;

-- Q10. Churn by number of products (groups with 3-4 products are small)
SELECT NumOfProducts, COUNT(*) AS customers,
       ROUND(100.0 * SUM(Exited) / COUNT(*), 2) AS churn_rate_pct
FROM bank
GROUP BY NumOfProducts
ORDER BY NumOfProducts;

SELECT NumOfProducts, Geography, COUNT(*) AS customers,
       ROUND(100.0 * SUM(Exited) / COUNT(*), 2) AS churn_rate_pct
FROM bank
GROUP BY NumOfProducts, Geography
ORDER BY Geography, NumOfProducts;

-- Q11. Highest-risk customer profiles (only groups with at least 100 customers)
SELECT Geography, age_group, member_status, COUNT(*) AS customers,
       SUM(Exited) AS churned,
       ROUND(100.0 * SUM(Exited) / COUNT(*), 2) AS churn_rate_pct
FROM bank
GROUP BY Geography, age_group, member_status
HAVING COUNT(*) >= 100
ORDER BY churn_rate_pct DESC
LIMIT 10;
