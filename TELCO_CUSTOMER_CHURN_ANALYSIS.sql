-- =============================================================================
-- TELCO CUSTOMER CHURN ANALYSIS
-- Database : PostgreSQL
-- Dataset  : Telco Customer Churn (7,043 customers, split into 3 tables)
-- Skills   : JOINs, CTEs, CASE bucketing, window functions, aggregation
-- Analyse by : <KULDEEP SAINI> | GitHub: <https://github.com/kuldeepsaini-git>
-- =============================================================================

-- HOW TO RUN
--   1) Run PART 1 (schema)
--   2) Run PART 2 (analysis queries), one query at a time
-- =============================================================================


-- =============================================================================
-- PART 1: SCHEMA
-- =============================================================================

-- Drop child tables first, then the parent table (foreign-key order)
DROP TABLE IF EXISTS CUSTOMER_BILLING;
DROP TABLE IF EXISTS CUSTOMER_SERVICES;
DROP TABLE IF EXISTS CUSTOMERS;

-- Parent table: customers
CREATE TABLE CUSTOMERS (
	CUSTOMER_ID VARCHAR(30) PRIMARY KEY,
	GENDER VARCHAR(10),
	SENIOR_CITIZEN VARCHAR(5),
	PARTNER VARCHAR(5),
	DEPENDENTS VARCHAR(5),
	TENURE INT
);
-- Services each customer has subscribed to
CREATE TABLE CUSTOMER_SERVICES (
	CUSTOMER_ID VARCHAR(30) PRIMARY KEY REFERENCES CUSTOMERS (CUSTOMER_ID),
	PHONE_SERVICE VARCHAR(30),
	MULTIPLE_LINES VARCHAR(30),
	INTERNET_SERVICE VARCHAR(30),
	ONLINE_SECURITY VARCHAR(30),
	ONLINE_BACKUP  VARCHAR(30),
	DEVICE_PROTECTION VARCHAR(30),
	TECH_SUPPORT VARCHAR(30),
	STREAMING_TV VARCHAR(30),
	STREAMING_MOVIES VARCHAR(30)
);
-- Contract, billing and churn status
CREATE TABLE CUSTOMER_BILLING (
	CUSTOMER_ID VARCHAR(30) PRIMARY KEY REFERENCES CUSTOMERS (CUSTOMER_ID),
	CONTRACT VARCHAR(20),
	PAPERLESS_BILLING VARCHAR(10),
	PAYMENT_METHOD VARCHAR(50),
	MONTHLY_CHARGES NUMERIC(10, 2),
	TOTAL_CHARGES NUMERIC(10, 2),
	CHURN VARCHAR(10)
);


-- Quick check (expected: 7043 in every table)
SELECT
    (SELECT COUNT(*) FROM customers)  AS customers_rows,
    (SELECT COUNT(*) FROM customer_services) AS services_rows,
    (SELECT COUNT(*) FROM customer_billing) AS billing_rows;

select
(select * from customers) ,
(select * from customer_services),
(select * from customer_billing);

-- =============================================================================
-- PART 2: ANALYSIS QUERIES
-- =============================================================================


-- -----------------------------------------------------------------------------
-- 1) How many total customers does the company have?

-- Query:
SELECT
    COUNT(customer_id) AS Total_customers,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS Churned_customers,
    SUM(CASE WHEN churn = 'Yes' THEN 0 ELSE 1 END) AS Stayed_customers,
    ROUND(SUM(CASE WHEN churn = 'Yes' THEN 1.0 ELSE 0 END)* 100.0 / 
	COUNT(*), 2)  AS Churn_percentage
FROM customer_billing;

-- Explanation:
-- Counts all customers, how many churned, how many were stay connected
-- and overall churn rate.

-- Insight:
-- The company has 7,043 customers ,5174 of them stay retained 
-- while 1,869 churned (about 26.54 %) 
-- which is a significant loss of the customer base.


-- -----------------------------------------------------------------------------
-- 2) Which contract type has the highest churn rate?

-- Query:
SELECT
    contract,
    COUNT(customer_id) AS total_customers,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(SUM(CASE WHEN churn = 'Yes' THEN 1.0 ELSE 0 END)
          * 100.0 / COUNT(*), 2) AS churn_rate_by_total_contract
FROM customer_billing
GROUP BY contract
ORDER BY churn_rate_by_total_contract DESC;

-- Explanation:
-- Groups billing data by contract type, counts total and churned customers
-- per group, and calculates the churn rate for each contract type.

-- Insight:
-- Month-to-month contracts are  primary driver of attrition with a churn
-- rate of 42.71%. Moving a customer to a one-year contract cuts churn to
-- 11.27%, and two-year contracts give highest loyalty at just 2.83%.


-- -----------------------------------------------------------------------------
-- 3) What is the average monthly revenue per customer?

-- Query:
SELECT
    ROUND(AVG(monthly_charges), 2) AS Average_monthly_revenue_per_customer
FROM customer_billing;

-- Explanation:
-- Averages monthly charges across all customer records to set a baseline
-- revenue metric (includes both active and churned customers).

-- Insight:
-- The average customer pays roughly 64.76 per month. This is the baseline.

-- -----------------------------------------------------------------------------
-- 4) How much does each contract type contribute to total churn?

-- Query:
SELECT
    contract,
    COUNT(*) AS Churned_customers,
    ROUND(COUNT(*) * 100.0 /
      (SELECT COUNT(*) FROM customer_billing WHERE churn = 'Yes'), 2)
       AS percentage_of_total_customer_churn
FROM customer_billing
WHERE churn = 'Yes'
GROUP BY contract
ORDER BY churned_customers DESC;

-- Explanation:
-- Filters to churned customers only and shows what share of all lost
-- customers comes from each contract type. 
-- (Query 2 shows churn RATE inside each contract; this query shows each contract's SHARE of total churn.)

-- Insight:
-- Month-to-month contracts make up large majority of all churned customers,
-- making them main source of customer attrition.


-- -----------------------------------------------------------------------------
-- 5) What is the churn rate by internet service type?

-- Query:
SELECT
    cs.internet_service,
    COUNT(cs.customer_id) AS total_customers,
    SUM(CASE WHEN cb.churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(SUM(CASE WHEN cb.churn = 'Yes' THEN 1.0 ELSE 0 END)* 100.0 / COUNT(*), 2) 
	AS churn_rate_by_internet_services
FROM customer_billing AS cb JOIN customer_services AS cs
 ON cb.customer_id = cs.customer_id
GROUP BY cs.internet_service
ORDER BY churn_rate_by_internet_services DESC;

-- Explanation:
-- Joins billing and services tables to calculate churn rate for each
-- internet service category.

-- Insight:
-- Fiber optic customers churn most : about 42% (1,297 of 3,096 users).
-- DSL customers churn at about 19%, and customers with No internet service
-- churn least at about 7%.


-- -----------------------------------------------------------------------------
-- 6) What is the churn rate by payment method?

-- Query:
SELECT
    payment_method,
    COUNT(customer_id) AS total_customers,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(SUM(CASE WHEN churn = 'Yes' THEN 1.0 ELSE 0 END)
     * 100.0 / COUNT(*), 2) AS churn_rate_by_payment_method,
	ROUND(SUM(CASE WHEN churn = 'Yes' THEN 1.0 ELSE 0 END)
     * 100.0 /( select count(*) from customer_billing where churn = 'Yes'), 2) AS percentage_of_total_customer_churn
FROM customer_billing
GROUP BY payment_method
ORDER BY churn_rate_by_payment_method DESC;

-- Explanation:
-- Calculates the churn rate percentage for each payment method.

-- Insight:
-- Electronic-check customers have highest churn rate (45.29%), while
-- automatic payments (credit card / bank transfer) have the lowest (about
-- 15-17%). Automatic payment is linked to stronger retention, so encouraging
-- customers to switch to auto-pay could help reduce churn.


-- -----------------------------------------------------------------------------
-- 7) Does having a partner affect churn?

-- Query:
SELECT
    c.partner,
    COUNT(*) AS Total_customers,
    SUM(CASE WHEN cb.churn = 'Yes' THEN 1 ELSE 0 END) AS Churned_customers,
    ROUND(SUM(CASE WHEN cb.churn = 'Yes' THEN 1.0 ELSE 0 END)
          * 100.0 / COUNT(*), 2) AS Churn_rate_by_partner
FROM customers AS c JOIN customer_billing AS cb
 ON c.customer_id = cb.customer_id
GROUP BY c.partner
ORDER BY Churn_rate_by_partner DESC;

-- Explanation:
-- Compares churn rates between customers with partner and without a partner.

-- Insight:
-- Customers without a partner churn more (32.96%) than those with a partner
-- (19.66%). Partnership status is associated with greater customer stability,
-- possibly because household accounts are less likely to switch providers.


-- -----------------------------------------------------------------------------
-- 8) Is churn different between male and female customers?

-- Query:
SELECT
    c.gender,
    COUNT(c.customer_id) AS Total_customers,
    SUM(CASE WHEN cb.churn = 'Yes' THEN 1 ELSE 0 END) AS Churned_customers,
    ROUND(SUM(CASE WHEN cb.churn = 'Yes' THEN 1.0 ELSE 0 END)
      * 100.0 / COUNT(c.customer_id), 2) AS Churn_rate_by_gender
FROM customers AS c
JOIN customer_billing AS cb
    ON c.customer_id = cb.customer_id
GROUP BY c.gender;

-- Explanation:
-- Compares churn rates between male and female customers.

-- Insight:
-- The two rates are almost identical (a gap of only 0.76 percentage points),
-- so gender has no meaningful impact on churn.


-- -----------------------------------------------------------------------------
-- 9) How does churn vary by customer tenure?

-- Query:
SELECT
    CASE
        WHEN c.tenure <= 12 THEN '0-12 Months'
        WHEN c.tenure <= 24 THEN '13-24 Months'
        WHEN c.tenure <= 48 THEN '25-48 Months'
        ELSE '49+ Months'
        END AS tenure_group,
    COUNT(c.customer_id) AS total_customers,
    SUM(CASE WHEN cb.churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(SUM(CASE WHEN cb.churn = 'Yes' THEN 1.0 ELSE 0 END)
      * 100.0 / COUNT(c.customer_id), 2) AS churn_rate_by_tenure_group
FROM customers AS c JOIN customer_billing AS cb
 ON c.customer_id = cb.customer_id
GROUP BY tenure_group
ORDER BY MIN(c.tenure);

-- Explanation:
-- Segments customers into tenure groups (0-12, 13-24, 25-48, 49+ months)
-- and calculates the churn rate of each group.

-- Insight:
-- New customers (0-12 months) have a very high churn rate of 47.44%, while
-- long-term customers (49+ months) show strong retention with only 9.51%.


-- -----------------------------------------------------------------------------
-- 10) Do customers with longer contracts generate higher lifetime revenue?

-- Query:
SELECT
    contract,
    COUNT(customer_id) AS Total_customers,
    ROUND(SUM(total_charges), 2) AS Total_revenue,
    ROUND(AVG(total_charges), 2) AS Avg_lifetime_revenue
FROM customer_billing
GROUP BY contract
ORDER BY Total_revenue DESC;

-- Explanation:
-- Groups customers by contract type and computes the total and 
-- average lifetime revenue (total_charges) for each group.

-- Insight:
-- Longer contracts generate significantly higher lifetime value. Two-year
-- customers yield about 2.7x more average lifetime revenue than
-- month-to-month customers, mainly because they stay longer.


-- -----------------------------------------------------------------------------
-- 11) How does customer value differ between churned and retained customers?

-- Query:
SELECT
    churn,
    COUNT(customer_id) AS Total_customers,
    ROUND(SUM(total_charges), 2) AS Total_revenue,
	ROUND(SUM(total_charges) * 100 / (select SUM(total_charges) from customer_billing) ,2 ) 
	as percentage_of_total_revenue,
    ROUND(AVG(total_charges), 2) AS Avg_lifetime_revenue
FROM customer_billing
GROUP BY churn;

-- Explanation:
-- Splits customers by churn status (Yes / No) and compares their total and
-- average lifetime revenue.

-- Insight:
-- Retained customers have a much higher average lifetime value (2,549.91)
-- than churned customers (1,531.80), as churned customers leave earlier and
-- therefore generate less revenue over their lifetime.


-- -----------------------------------------------------------------------------
-- 12) Which internet service generates the highest revenue?

-- Query:
SELECT
    cs.internet_service,
    COUNT(cs.customer_id) AS total_customers,
    ROUND(SUM(cb.total_charges), 2) AS total_revenue,
    ROUND(AVG(cb.total_charges), 2) AS Avg_lifetime_revenue
FROM customer_billing AS cb JOIN customer_services AS cs
    ON cs.customer_id = cb.customer_id
GROUP BY cs.internet_service
ORDER BY total_revenue DESC;

-- Explanation:
-- Joins billing and services tables to total up lifetime revenue for each
-- internet service type (Fiber optic, DSL, No internet).

-- Insight:
-- Fiber optic generates the highest total revenue (about 9.92M) and the
-- highest average lifetime revenue per customer, thanks to its large
-- customer base and premium pricing. It is also the service with the
-- highest churn (see Query 5).


-- -----------------------------------------------------------------------------
-- 13) Average monthly charge: churned vs. retained customers

-- Query:
SELECT
    churn,
    COUNT(monthly_charges) AS total_customers,
    ROUND(AVG(monthly_charges), 2) AS Avg_monthly_charges
FROM customer_billing
GROUP BY churn;

-- Explanation:
-- Compares the average monthly bill of customers who churned with those
-- who stayed.

-- Insight:
-- Churned customers pay a higher average monthly charge (74.44) than
-- retained customers (61.27). This suggests that higher-priced plans are
-- associated with churn, possibly due to price sensitivity.


-- -----------------------------------------------------------------------------
-- 14) Are customers with higher monthly charges more likely to churn?

-- Query:
SELECT
    CASE
        WHEN monthly_charges < 30  THEN 'LOW (< 30)'
        WHEN monthly_charges <= 70 THEN 'MEDIUM (30-70)'
        ELSE 'HIGH (> 70)'
    END AS monthly_charge_bracket,
    COUNT(customer_id) AS total_customers,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(SUM(CASE WHEN churn = 'Yes' THEN 1.0 ELSE 0 END)
     * 100.0 / COUNT(customer_id), 2) AS churn_rate_monthly_charge_bracket
FROM customer_billing
GROUP BY monthly_charge_bracket
ORDER BY churn_rate_monthly_charge_bracket DESC;

-- Explanation:
-- Segments customers into three monthly-charge brackets (Low < 30,
-- Medium 30-70, High > 70) and calculates  churn rate percentage for each.

-- Insight:
-- Yes. Customers with high monthly bills churn at 35.36%, nearly 3.5 times
-- rate of customers with the lowest bills.


-- -----------------------------------------------------------------------------
-- 15) Which customer segments have high revenue but high churn?

-- Query:
SELECT
    cb.contract,
    cs.internet_service,
    COUNT(cb.customer_id) AS total_customers,
    ROUND(AVG(cb.monthly_charges), 2) AS avg_monthly_charges,
    ROUND(SUM(cb.total_charges), 2) AS total_revenue,
    ROUND(SUM(CASE WHEN cb.churn = 'Yes' THEN 1.0 ELSE 0 END)
      * 100.0 / COUNT(cb.customer_id), 2) AS churn_rate_by_contract_internet_service
FROM customer_billing AS cb
JOIN customer_services AS cs
    ON cb.customer_id = cs.customer_id
GROUP BY cb.contract, cs.internet_service
ORDER BY churn_rate_by_contract_internet_service DESC, total_revenue DESC;

-- Explanation:
-- Groups customers by contract type AND internet service to find specific
-- segments, then compares their revenue with their churn rate.

-- Insight:
-- The Month-to-month + Fiber optic segment is the biggest high-revenue,
-- high-risk segment: it generates over 4.19M in revenue but churns at
-- 54.61%, driven by high bills combined with the freedom to cancel anytime.


-- -----------------------------------------------------------------------------
-- 16) Find the top 10 highest-value customers

-- Query:
SELECT
    cb.customer_id,
    c.tenure,
    cb.contract,
    cb.churn,
    cb.monthly_charges,
    cb.total_charges,
    DENSE_RANK() OVER (ORDER BY cb.total_charges DESC NULLS LAST) AS value_rank
FROM customer_billing AS cb JOIN customers AS c
    ON cb.customer_id = c.customer_id
ORDER BY value_rank
LIMIT 10;

-- Explanation:
-- Joins customers and billing tables and ranks customers by lifetime revenue
-- (total_charges) using DENSE_RANK(). NULLS LAST makes sure customers with
-- missing total_charges never appear at the top of the ranking.

-- Insight:
-- The highest-value customers have a tenure of 71-72 months and premium
-- monthly bills above 114. Most are on two-year contracts, but some
-- high-paying month-to-month or one-year accounts 
-- remain at risk of churning.


-- -----------------------------------------------------------------------------
-- 17) Create a customer risk classification (Low / Medium / High Risk)

-- Query:
WITH risk_classification AS (
    SELECT
        c.customer_id,
        cb.churn,
        cb.total_charges,
        CASE
            WHEN cb.contract = 'Month-to-month'
                 AND cb.monthly_charges > 70
                 AND c.tenure <= 12  
				 THEN 'High Risk'
            WHEN cb.contract = 'Two year' OR (c.tenure > 48
			AND cb.monthly_charges <= 70) 
				 THEN 'Low Risk'
            ELSE 'Medium Risk'
        END AS risk_category
    FROM customers AS c
    JOIN customer_billing AS cb
        ON c.customer_id = cb.customer_id
)
SELECT
    risk_category,
    COUNT(customer_id) AS total_customers,
    ROUND(AVG(total_charges), 2) AS avg_total_charges,
    SUM(CASE WHEN churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(SUM(CASE WHEN churn = 'Yes' THEN 1.0 ELSE 0 END) * 100.0 
	/ COUNT(*), 2) AS churn_rate_by_risk_category
FROM risk_classification
GROUP BY risk_category
ORDER BY churn_rate_by_risk_category DESC;

-- Explanation:
-- A CASE statement assigns each customer to a risk bucket using contract,
-- monthly charges and tenure. A CTE then measures how many customers in each
-- bucket actually churned, to check that the rules work.

-- Insight:
-- High-risk customers: about 7 in 10 (69.04%) churn.
-- Low-risk customers: very loyal, with only 3.41% churn.
-- The simple rule-based score separates the two groups clearly.


-- -----------------------------------------------------------------------------
-- 18) How does the number of subscribed services affect churn?

-- Query:
WITH subscriptions_count AS (
    SELECT
        customer_id,
        (CASE WHEN phone_service = 'Yes' THEN 1 ELSE 0 END +
         CASE WHEN multiple_lines = 'Yes' THEN 1 ELSE 0 END +
         CASE WHEN internet_service != 'No'  THEN 1 ELSE 0 END +
         CASE WHEN online_security = 'Yes' THEN 1 ELSE 0 END +
         CASE WHEN online_backup  = 'Yes' THEN 1 ELSE 0 END +
         CASE WHEN device_protection = 'Yes' THEN 1 ELSE 0 END +
         CASE WHEN tech_support = 'Yes' THEN 1 ELSE 0 END +
         CASE WHEN streaming_tv = 'Yes' THEN 1 ELSE 0 END +
         CASE WHEN streaming_movies = 'Yes' THEN 1 ELSE 0 END) AS service_count
    FROM customer_services
)
SELECT
    sc.service_count,
    COUNT(sc.customer_id) AS total_customers,
    SUM(CASE WHEN cb.churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(SUM(CASE WHEN cb.churn = 'Yes' THEN 1.0 ELSE 0 END)
          * 100.0 / COUNT(sc.customer_id), 2) AS churn_rate_by_service_count
FROM subscriptions_count AS sc
JOIN customer_billing AS cb
    ON sc.customer_id = cb.customer_id
GROUP BY sc.service_count
ORDER BY sc.service_count;

-- Explanation:
-- Counts how many services each customer has, groups customers by that
-- count, and calculates the churn rate for each group.

-- Insight:
-- Churn is not linear. Customers with a small bundle (3 services) peak at
-- a 44.92% churn rate, likely because they pay a lot without the security
-- and support add-ons that make a plan "sticky". Fully bundled customers
-- (8-9 services) are the most loyal, with only 5.29% churn.


-- =============================================================================
-- END OF ANALYSIS
-- =============================================================================
