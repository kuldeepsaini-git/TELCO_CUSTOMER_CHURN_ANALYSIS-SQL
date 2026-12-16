# Telco Customer Churn Analysis using SQL

> An end-to-end SQL project that analyses 7,043 telecom customers in PostgreSQL to find **who churns, why they churn, and what the business can do about it**.

![PostgreSQL](https://img.shields.io/badge/Database-PostgreSQL-336791?logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/Language-SQL-0FA3B1)
![Queries](https://img.shields.io/badge/Queries-18-F25C54)
![Dataset](https://img.shields.io/badge/Data-Kaggle-20BEFF?logo=kaggle&logoColor=white)

---

## Table of Contents

1. [Project Summary](#project-summary)
2. [Overview](#overview)
3. [Problem Statement](#problem-statement)
4. [Dataset and Schema](#dataset-and-schema)
5. [Tools and Technologies](#tools-and-technologies)
6. [Methods and SQL Concepts Used](#methods-and-sql-concepts-used)
7. [Business Questions Answered](#business-questions-answered)
8. [Key Insights](#key-insights)
9. [Output](#output)
10. [Results and Recommendations](#results-and-recommendations)
11. [About the Presentation (PPT)](#about-the-presentation-ppt)
12. [Project Structure](#project-structure)
13. [How to Run the Project](#how-to-run-the-project)
14. [Conclusion](#conclusion)
15. [Author and Contact](#author-and-contact)

---

## Project Summary

A SQL-only churn analysis on a telecom dataset: 18 business questions, answered with joins, CTEs, CASE logic and window functions, ending in a customer risk score and actionable retention recommendations.

## Overview

Customer churn (customers leaving the service) is one of the costliest problems for a subscription business, because winning a new customer is usually more expensive than keeping an existing one.

In this project I took a telecom customer dataset from Kaggle, loaded it into **PostgreSQL**, organised it into three related tables, and wrote **18 SQL queries** that move from basic questions ("How many customers do we have?") to advanced analysis ("Which high-revenue segments are also high-churn?" and "Can we classify customers into risk groups?").

Every query in the SQL file is documented in three parts: the **Query**, an **Explanation** of the logic, and the business **Insight** it produced.

## Problem Statement

The telecom company is losing a large share of its customers. Management needs data-backed answers to questions like:

- How big is the churn problem?
- Which contracts, services, payment methods and customer groups are most likely to churn?
- How much revenue is at risk, and from which segments?
- Can customers be classified by churn risk, so retention teams know where to act first?

The goal of this project is to answer these questions using SQL and turn the findings into practical business recommendations.

## Dataset and Schema

**Source:** [Telco Customer Churn dataset on Kaggle](https://www.kaggle.com/datasets/blastchar/telco-customer-churn)

| Item | Detail |
|---|---|
| Records | 7,043 customers |
| Churned customers | 1,869 (26.54%) |
| Retained customers | 5,174 |
| Original format | Single CSV file |
| Used in this project | Split into 3 related tables (star schema) in PostgreSQL |

The original single file was organised into three tables linked by `customer_id`:

| Table | What it stores |
|---|---|
| `customers` | Demographics: gender, senior citizen, partner, dependents, tenure (months) |
| `customer_services` | Subscribed services: phone, multiple lines, internet type, security, backup, device protection, tech support, streaming |
| `customer_billing` | Contract type, paperless billing, payment method, monthly charges, total charges, churn flag |

## Tools and Technologies

| Tool | Purpose |
|---|---|
| **Excel** | Transform/Creating tables and importing CSV data |
| **PostgreSQL** | Database and query execution |
| **Kaggle** | Dataset source |
| **Microsoft PowerPoint** | Presenting the findings |
| **Git and GitHub** | Version control and project sharing |

## Methods and SQL Concepts Used

The project follows a simple analytics workflow: **load data, validate it, explore it, segment it, and then score it**.

| Concept | Where it is used |
|---|---|
| `JOIN` across tables | Linking demographics, services and billing |
| Aggregate functions (`COUNT`, `SUM`, `AVG`, `ROUND`) | Churn counts, revenue and averages |
| Conditional aggregation (`SUM(CASE WHEN ...)`) | Churn rate calculations |
| `CASE` bucketing | Tenure groups, monthly-charge brackets, risk categories |
| Subqueries | Share of total churn by contract |
| CTEs (`WITH`) | Risk classification and service-count analysis |
| Window functions (`DENSE_RANK`) | Ranking the top 10 customers by lifetime value |
| `GROUP BY` / `ORDER BY` | Segment-level comparisons |

## Business Questions Answered

| # | Question | Theme |
|---|---|---|
| 1 | How many total customers does the company have? | Overview |
| 2 | Which contract type has the highest churn rate? | Contract |
| 3 | What is the average monthly revenue per customer? | Revenue |
| 4 | What share of total churn comes from each contract? | Contract |
| 5 | What is the churn rate by internet service type? | Services |
| 6 | What is the churn rate by payment method? | Billing |
| 7 | Does having a partner affect churn? | Demographics |
| 8 | Is churn different between male and female customers? | Demographics |
| 9 | How does churn vary by customer tenure? | Tenure |
| 10 | Do longer contracts generate higher lifetime revenue? | Revenue |
| 11 | How does customer value differ between churned and retained customers? | Revenue |
| 12 | Which internet service generates the highest revenue? | Revenue |
| 13 | What is the average monthly charge: churned vs. retained? | Pricing |
| 14 | Are customers with higher monthly charges more likely to churn? | Pricing |
| 15 | Which segments have high revenue but high churn? | Segmentation |
| 16 | Who are the top 10 highest-value customers? | Customer value |
| 17 | Can customers be classified as Low / Medium / High risk? | Risk scoring |
| 18 | How does the number of subscribed services affect churn? | Services |

## Key Insights

**Overall**
- 7,043 customers, of which **1,869 churned (26.54%)**, which is roughly 1 in 4 customers.

**Contracts**
- Month-to-month customers churn at **42.71%**, one-year at **11.27%**, and two-year at only **2.83%**.
- Two-year contracts generate the highest total revenue (6,283,253.70) and the highest average revenue per customer (3,706.93), versus 1,369.25 for month-to-month customers.

**Customer profile**
- Customers in their first year (0-12 months) churn at **47.44%**, while customers with 49+ months churn at only **9.51%**.
- Customers without a partner churn more (**32.96%**) than customers with a partner (**19.66%**).
- Gender has no meaningful effect (a difference of only 0.76 percentage points).

**Services and payment**
- Fiber optic customers churn at about **42%** (1,297 of 3,096), DSL at about 19%, and customers with no internet at about 7%.
- Electronic-check payers churn at **45.29%**, while automatic payment users churn at roughly 15-17%.

**Pricing and value**
- Churned customers pay more per month on average (**74.44** vs **61.27**).
- Customers with high monthly bills (above 70) churn at **35.36%**, nearly 3.5x the lowest bracket.
- Retained customers have a much higher average lifetime value (**2,549.91** vs **1,531.80**).

**Revenue at risk**
- Fiber optic is the top revenue source (**9,923,622.95**) and also the highest-churn service.
- The **Month-to-month + Fiber optic** segment generates over **$4.19M** but churns at **54.61%**, making it the biggest revenue leak.

**Risk score and bundles**
- High-risk customers (rule-based on contract, monthly charges and tenure) churn at **69.04%**; low-risk customers churn at only **3.41%**.
- Customers with only 3 services peak at **44.92%** churn, while fully bundled customers (8-9 services) churn at just **5.29%**.

## Output

Each query returns a small result table that answers one business question. for example:

| Query | What the output shows |
|---|---|
| Q1 | Total, churned and retained customers with churn % |
| Q2 | Churn rate by contract type |
| Q9 | Churn rate by tenure group |
| Q15 | Revenue vs. churn for each contract + internet-service segment |
| Q16 | Top 10 customers ranked by lifetime revenue |
| Q17 | Customer count, average revenue and churn rate for each risk category |

## Results and Recommendations

The analysis points to four practical actions:

| Finding | Recommended action |
|---|---|
| Month-to-month contracts drive most churn | Offer discounts or perks to move customers to one- or two-year plans |
| The first 12 months are the riskiest | Build an onboarding programme and regular check-ins for new customers |
| Electronic-check payers churn the most | Reward customers for switching to automatic card or bank payments |
| Fiber optic is high-revenue but high-churn | Bundle security and support add-ons, and target High Risk customers with retention offers |

## About the Presentation (PPT)

The folder `presentation/` contains an 11-slide deck that turns the SQL findings into a business story:

1. Title
2. Data and approach
3. Overall churn
4. Contracts decide who leaves
5. New and single customers churn
6. Fiber and e-check are hot spots
7. High bills, lower lifetime value
8. The biggest revenue leak
9. Risk score and bundles work
10. What to do next (recommendations)
11. Thank you / links


## Project Structure

```
telco-churn-sql-analysis/
├── README.md
├── data/                  <- Kaggle CSV files (or a link to the dataset)
├── sql/
│   └── churn_analysis_queries.sql
├── results/               <- screenshots of query outputs
└── presentation/
    └── telco_churn_presentation.pptx
```


## How to Run the Project

1. **Get the data.** Download the Telco Customer Churn dataset from Kaggle (link in the [Dataset](#dataset-and-schema) section).
2. **Split the CSV into three files** by columns: `customers.csv`, `customer_services.csv` and `customer_billing.csv`. Each file must contain `customer_id`.
3. **Create a database**, for example:
   ```sql
   CREATE DATABASE telco_churn;
   ```
4. **Create the tables.** Run the `CREATE TABLE` section at the top of `sql/churn_analysis_queries.sql`.
5. **Import the data.** In pgAdmin, right-click each table, choose *Import/Export Data*, and select the matching CSV with *Header = on*. Or use `psql`:
   ```sql
   \copy customers         FROM 'data/customers.csv'         WITH (FORMAT csv, HEADER true);
   \copy customer_services FROM 'data/customer_services.csv' WITH (FORMAT csv, HEADER true);
   \copy customer_billing  FROM 'data/customer_billing.csv'  WITH (FORMAT csv, HEADER true);
   ```
6. **Check the import.** Each table should have **7,043 rows**:
   ```sql
   SELECT COUNT(*) FROM customers;
   ```
7. **Run the analysis.** Execute the queries one at a time (Query 1 to Query 18) and compare your results with the insights in this README.

> **Data note:** In the raw dataset, `TotalCharges` is blank for 11 customers who have a tenure of 0. Convert those blanks to empty values (NULL) before importing so that the `NUMERIC` column loads correctly.

## Conclusion

Churn in this dataset is **not random**. It is concentrated in customers who are new, on flexible month-to-month contracts, paying high monthly bills on fiber optic plans, and paying by electronic check. In contrast, customers on long contracts, with automatic payments, with a partner, or with several bundled services are far more loyal.

A simple SQL-based risk score was enough to separate customers with a 69.04% churn rate from those with a 3.41% churn rate, showing that useful retention targeting does not require complex machine learning, only well-structured data and clear business logic.

**Next steps:** build a Power BI dashboard on top of these queries, and extend the analysis with a predictive churn model in Python.


## Author and Contact

**NAME - KULDEEP SAINI **
Data Analyst | SQL | PostgreSQL | Power BI Developer

-  Email: [kuldeepsaini11444@gmail.com]
-  LinkedIn: [www.linkedin.com/in/thekuldeepsaini11444]
-  GitHub: [https://github.com/kuldeepsaini-git]

If you found this project useful, please give it a star on GitHub and feel free to connect with me.
