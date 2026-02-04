/*Task-1:Explore DDL and DML Commands*/

CREATE TABLE bank_churn (
    row_number INT,
    customer_id BIGINT PRIMARY KEY,
    surname VARCHAR(50),
    credit_score INT,
    geography VARCHAR(20),
    gender VARCHAR(10),
    age INT,
    tenure INT,
    balance NUMERIC(12,2),
    num_of_products INT,
    has_cr_card INT,
    is_active_member INT,
    estimated_salary NUMERIC(12,2),
    exited INT
);

SELECT COUNT(*) FROM bank_churn;


/*Churned vs Retained*/
SELECT exited, COUNT(*) 
FROM bank_churn
GROUP BY exited


/*Country-wise churn*/
SELECT geography,
       COUNT(*) AS total_customers,
       SUM(exited) AS churned,
       ROUND(100.0 * SUM(exited)/COUNT(*),2) AS churn_rate
FROM bank_churn
GROUP BY geography
ORDER BY churn_rate DESC;


/*Gender-wise churn*/
SELECT gender,
       COUNT(*) AS total,
       SUM(exited) AS churned,
       ROUND(100.0 * SUM(exited)/COUNT(*),2) AS churn_rate
FROM bank_churn
GROUP BY gender;


/*Age group churn*/
SELECT 
CASE 
   WHEN age < 30 THEN 'Under 30'
   WHEN age BETWEEN 30 AND 45 THEN '30-45'
   WHEN age BETWEEN 46 AND 60 THEN '46-60'
   ELSE 'Above 60'
END AS age_group,
COUNT(*) AS total,
SUM(exited) AS churned,
ROUND(100.0 * SUM(exited)/COUNT(*),2) AS churn_rate
FROM bank_churn
GROUP BY age_group
ORDER BY churn_rate DESC;


/*Active vs Inactive*/
SELECT 
CASE 
   WHEN is_active_member=1 THEN 'Active'
   ELSE 'Inactive'
END AS status,
COUNT(*) AS total,
SUM(exited) AS churned,
ROUND(100.0 * SUM(exited)/COUNT(*),2) AS churn_rate
FROM bank_churn
GROUP BY status;


/*Product vs churn*/
SELECT num_of_products,
       COUNT(*) AS total,
       SUM(exited) AS churned,
       ROUND(100.0 * SUM(exited)/COUNT(*),2) AS churn_rate
FROM bank_churn
GROUP BY num_of_products
ORDER BY churn_rate DESC;


/*Balance based churn*/
SELECT 
CASE 
   WHEN balance=0 THEN 'Zero Balance'
   WHEN balance<50000 THEN 'Low'
   WHEN balance BETWEEN 50000 AND 100000 THEN 'Medium'
   ELSE 'High'
END AS balance_group,
COUNT(*) AS total,
SUM(exited) AS churned,
ROUND(100.0 * SUM(exited)/COUNT(*),2) AS churn_rate
FROM bank_churn
GROUP BY balance_group
ORDER BY churn_rate DESC;


/* Task-2: Summary Statistics*/
/*Average (Mean) Credit Score & Balance*/
SELECT 
    ROUND(AVG(credit_score), 2) AS avg_credit_score,
    ROUND(AVG(balance), 2) AS avg_balance
FROM bank_churn;

/*Median Credit Score & Balance*/
SELECT
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY credit_score) AS median_credit_score,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY balance) AS median_balance
FROM bank_churn;


/*Task-3:Determine the metrics to understand Customer Churn*/
/*Overall Churn Rate*/
SELECT
    COUNT(*) AS total_customers,
    SUM(exited) AS churned_customers,
    ROUND(100.0 * SUM(exited) / COUNT(*), 2) AS churn_rate
FROM bank_churn;


/*Activity Status (Active vs Inactive)*/
SELECT
    CASE
        WHEN is_active_member = 1 THEN 'Active'
        ELSE 'Inactive'
    END AS activity_status,
    COUNT(*) AS total_customers,
    SUM(exited) AS churned_customers,
    ROUND(100.0 * SUM(exited) / COUNT(*), 2) AS churn_rate
FROM bank_churn
GROUP BY activity_status;


/*Number of Products*/
SELECT
    num_of_products,
    COUNT(*) AS total_customers,
    SUM(exited) AS churned_customers,
    ROUND(100.0 * SUM(exited) / COUNT(*), 2) AS churn_rate
FROM bank_churn
GROUP BY num_of_products
ORDER BY churn_rate DESC;


/*Age Group Segmentation*/
SELECT
    CASE
        WHEN age < 30 THEN 'Under 30'
        WHEN age BETWEEN 30 AND 45 THEN '30-45'
        WHEN age BETWEEN 46 AND 60 THEN '46-60'
        ELSE 'Above 60'
    END AS age_group,
    COUNT(*) AS total_customers,
    SUM(exited) AS churned_customers,
    ROUND(100.0 * SUM(exited) / COUNT(*), 2) AS churn_rate
FROM bank_churn
GROUP BY age_group
ORDER BY churn_rate DESC;


/*Tenure-Based Churn*/
SELECT
    tenure,
    COUNT(*) AS total_customers,
    SUM(exited) AS churned_customers,
    ROUND(100.0 * SUM(exited) / COUNT(*), 2) AS churn_rate
FROM bank_churn
GROUP BY tenure
ORDER BY tenure;


/*Conclusion-
Customer churn is mainly
driven by tenure, activity
level, age group, and product
usage. Early engagement and
targeted retention strategies
can significantly reduce
churn.*/

/*Cohort your Customers*/
/* Task-1: Write the Final Query to identify the Churned/Non-churned Customers*/
SELECT
    customer_id,
    credit_score,
    geography,
    gender,
    age,
    tenure,
    balance,
    num_of_products,
    is_active_member,
    estimated_salary,
    CASE
        WHEN exited = 1 THEN 'Churned'
        ELSE 'Retained'
    END AS customer_status
FROM bank_churn;


/* 1) Top 5 CHURNED customers by highest balance */
SELECT *
FROM (
    SELECT
        customer_id,
        balance,
        credit_score,
        age,
        geography,
        RANK() OVER (ORDER BY balance DESC) AS rnk_balance
    FROM bank_churn
    WHERE exited = 1
) t
WHERE rnk_balance <= 5;

/* Pattern:
   High-balance customers can still churn → engagement matters more than wealth.
*/


/* 2) Top 10 CHURNED customers with lowest credit score */
SELECT *
FROM (
    SELECT
        customer_id,
        credit_score,
        age,
        balance,
        RANK() OVER (ORDER BY credit_score ASC) AS rnk_credit
    FROM bank_churn
    WHERE exited = 1
) t
WHERE rnk_credit <= 10;

/* Pattern:
   Lower credit score customers churn more → higher risk / dissatisfaction.
*/

/* 3) Top 3 CHURNED customers with longest tenure */
SELECT *
FROM (
    SELECT
        customer_id,
        tenure,
        is_active_member,
        num_of_products,
        ROW_NUMBER() OVER (ORDER BY tenure DESC) AS rn
    FROM bank_churn
    WHERE exited = 1
) t
WHERE rn <= 3;
/* Pattern:
Even long-term customers can churn.Loyalty alone is not enough without engagement.
*/

/* Top 5 Customers for Reduced Interest Rate Offer*/
  
/*
Criteria used:
- exited = 0        → not churned yet (recoverable)
- is_active_member=0 → inactive (high churn risk)
- high balance     → high value
- high credit score→ low risk
*/


SELECT *
FROM (
    SELECT
        customer_id,
        credit_score,
        balance,
        tenure,
        num_of_products,
        is_active_member,
        ROW_NUMBER() OVER (
            ORDER BY balance DESC, credit_score DESC
        ) AS priority_rank
    FROM bank_churn
    WHERE exited = 0
      AND is_active_member = 0
) priority_customers
WHERE priority_rank <= 5;



/* Pattern:
  Inactive customers are the highest churn risk.
  High balance does not guarantee loyalty.
  Engagement matters more than salary or credit score alone.*/

/* EXPECTED OUTCOME-
- Targeting high-value but inactive customers early
- Improved engagement through reduced interest rate
- Prevention of churn before it happens
- Protection of long-term customer value
*/


