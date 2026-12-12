<div align="center">

# 🏦 Bank Customer Churn Analysis

### Why do customers leave a bank, and who is most likely to leave next?

![SQL](https://img.shields.io/badge/SQL-DuckDB-FFF000?style=for-the-badge&logo=duckdb&logoColor=black)
![Python](https://img.shields.io/badge/Python-pandas-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![Google Colab](https://img.shields.io/badge/Google-Colab-F9AB00?style=for-the-badge&logo=googlecolab&logoColor=white)

**10,000 customers · 3 countries · 11 SQL queries · 3-page Power BI dashboard**

</div>

---

## 📌 At a glance

<div align="center">

| 👥 Customers | 🚪 Left the bank | 📉 Churn rate | 🇩🇪 Highest country | 🎯 Riskiest group |
|:---:|:---:|:---:|:---:|:---:|
| **10,000** | **2,037** | **20.4%** | **Germany 32.4%** | **86.3%** |

</div>

> **Headline:** 1 in 5 customers left. Germany churns at about **twice** the rate of France and Spain, and that gap is **not** explained by age, balance, activity or number of products.
> The riskiest group is **inactive German customers aged 50-59: 86.3% of them left.**

---

## 📑 Table of contents
[Dashboard](#-dashboard) · [Business questions](#-business-questions) · [Dataset](#-dataset) · [Tools](#-tools) · [Project structure](#-project-structure) · [How to reproduce](#-how-to-reproduce) · [Key findings](#-key-findings) · [Recommendations](#-recommendations) · [Limitations](#-limitations) · [Author](#-author)

---

## 📊 Dashboard

A 3-page interactive Power BI report. The file is in [`Power BI/`](Power%20BI/Bank_Churn_Dashboard.pbix).

### Page 1: Overview
Total customers, churned customers and churn rate, with country and gender slicers.

<div align="center">
<img src="Images/overview.png" alt="Overview page: KPI cards and churn rate by country" width="850">
</div>

### Page 2: What drives churn
Churn rate by age group, number of products, member status, and age group by country.

<div align="center">
<img src="Images/churn_drivers.png" alt="Churn drivers page: age, products, member status" width="850">
</div>

### Page 3: Who is at risk
Customer groups ranked by churn rate. Groups with fewer than 100 customers are hidden so that small groups do not mislead.

<div align="center">
<img src="Images/at_risk.png" alt="At-risk customer groups table" width="650">
</div>

---

## ❓ Business questions
1. How many customers leave, and does it differ by country?
2. Which customer characteristics (age, activity, number of products, balance) go with leaving?
3. Which groups of customers are most at risk?
4. What should the bank do about it?

## 🗂️ Dataset
One CSV file, 10,000 rows, one row per customer. Public data from Kaggle (Bank Customer Churn).

| Column | Meaning |
|---|---|
| `CustomerId`, `Surname` | identifiers (surname not used in the analysis) |
| `CreditScore`, `Age`, `Tenure`, `Balance`, `EstimatedSalary` | customer details |
| `Geography`, `Gender` | country (France, Germany, Spain) and gender |
| `NumOfProducts`, `HasCrCard`, `IsActiveMember` | products held, credit card, active member (1/0) |
| **`Exited`** | **1 = customer left the bank** |

✅ **Data quality:** no missing values and no duplicate customers. 3,617 customers (36.2%) have a zero balance, and none of them are in Germany (see finding 3).

## 🛠️ Tools
| Step | Tool |
|---|---|
| Explore and clean | Python (pandas) in Google Colab |
| Analyse | SQL with DuckDB: `GROUP BY`, `HAVING`, `CASE WHEN`, window functions, views |
| Visualise | Power BI (Power Query, DAX measures, slicers) |
| Publish | GitHub |

## 📁 Project structure
```text
Bank-Customer-Churn-Analysis/
├── data/Bank_Churn.csv               # raw data, 10,000 customers
├── sql/churn_analysis.sql            # all queries (Q1-Q11)
├── Power BI/Bank_Churn_Dashboard.pbix
├── Images/                           # dashboard screenshots
└── README.md
```

## ▶️ How to reproduce
1. The data is in `data/Bank_Churn.csv`.
2. In Google Colab: `pip install duckdb`, upload the repo files, then run the queries from `sql/churn_analysis.sql` (it reads `data/Bank_Churn.csv`), one at a time with `duckdb.sql(...)`.
3. Open `Power BI/Bank_Churn_Dashboard.pbix` in Power BI Desktop.

> **Churn rate** = customers who left ÷ customers in the group. Groups are compared by rate, never by raw count, because they differ in size.

---

## 🔍 Key findings

### 1️⃣ One in five customers left
2,037 of 10,000 customers left: a churn rate of **20.4%**.

### 2️⃣ Germany churns at about twice the rate of France and Spain

| Country | Customers | Churn rate |
|---|---:|---:|
| 🇩🇪 Germany | 2,509 | **32.4%** |
| 🇪🇸 Spain | 2,477 | 16.7% |
| 🇫🇷 France | 5,014 | 16.2% |

Germany has only 25% of the customers but about 40% of all churn (814 of 2,037).

### 3️⃣ The Germany gap is not explained by the obvious factors
I tested four explanations. None of them closes the gap.

| Explanation | What I found |
|---|---|
| 💰 **Balance** | Germany has no zero-balance accounts, while about 48% of French and Spanish customers do, so Germany's *average* balance looks twice as high (about 119,700 against 62,000). Among customers who have a balance, the three countries hold nearly the same amount, yet Germany still churns more (32.4% vs 18.2% France and 19.6% Spain). |
| 🎂 **Age** | Germany has the highest churn in every age group (for example 70.0% vs 51.6% and 45.7% at ages 50-59). |
| 🔄 **Activity** | Germany is higher among both active members (23.7% vs 11.5% and 10.8%) and inactive members (41.1% vs 21.1% and 23.4%). |
| 📦 **Number of products** | Germany is higher for customers with 1 product (42.9% vs 22.4% and 21.9%) and with 2 products (12.1% vs 5.7% and 7.4%). |

### 4️⃣ Customers with a zero balance churn less
In France 13.9% of zero-balance customers left, against 18.2% of those with a balance. In Spain it is 13.6% against 19.6%.

### 5️⃣ Churn peaks at ages 50-59

| Age group | Customers | Churn rate |
|---|---:|---:|
| Under 30 | 1,641 | 7.6% |
| 30-39 | 4,346 | 10.9% |
| 40-49 | 2,618 | 30.8% |
| **50-59** | 869 | **56.0%** |
| 60 and over | 526 | 27.9% |

Customers aged 40-59 are 35% of the bank but about **63% of all churn**. The same pattern appears in all three countries.

### 6️⃣ Inactive members churn at almost twice the rate of active members
Inactive members: **26.9%**. Active members: 14.3%. Inactive members are about 48% of customers but about 64% of all churn. The gap holds in every country (France 21.1% vs 11.5%, Germany 41.1% vs 23.7%, Spain 23.4% vs 10.8%).

### 7️⃣ Number of products

| Products | Customers | Churn rate |
|---:|---:|---:|
| 1 | 5,084 | 27.7% |
| 2 | 4,590 | **7.6%** |
| 3 | 266 | 82.7% |
| 4 | 60 | 100% |

Customers with 2 products are the most loyal. The 3- and 4-product groups are small (326 customers together), so treat those rates with caution.

### 8️⃣ Highest-risk profiles (groups of at least 100 customers)

| Country | Age | Status | Customers | Churn rate |
|---|---|---|---:|---:|
| 🇩🇪 Germany | 50-59 | Inactive | 146 | **86.3%** |
| 🇫🇷 France | 50-59 | Inactive | 152 | 77.6% |
| 🇩🇪 Germany | 40-49 | Inactive | 414 | 51.9% |
| 🇩🇪 Germany | 50-59 | Active | 131 | 51.9% |
| 🇩🇪 Germany | 40-49 | Active | 326 | 36.5% |

By rate, the riskiest group is inactive German customers aged 50-59. By volume, inactive German customers aged 40-49 lost the most (215 customers), followed by inactive French customers aged 40-49 (205).

---

## 💡 Recommendations
1. **Use inactivity as an early-warning signal.** Inactive customers are about twice as likely to leave. Run re-engagement offers for inactive customers, starting with those aged 40-59.
2. **Investigate Germany separately.** The data rules out age, balance, activity and products, so the bank needs other evidence, such as exit surveys, pricing and service comparisons or local competitors.
3. **Test adding a second product** for customers who hold only one (27.7% churn, against 7.6% with two products). Run it as an experiment first, because the data shows a link and cannot prove that a second product causes loyalty.
4. **Look closely at customers with 3-4 products.** Almost all of them leave, so these may be customers sold products they did not need or who had a poor experience. The group is small, so start with a sample review.

## ⚠️ Limitations
- The data is a single snapshot. It shows who left, not when or why.
- The findings show **associations, not causes**.
- The customers are in France, Germany and Spain. The results should not be assumed to apply to other markets.
- Zero-balance accounts are absent in Germany and common elsewhere. That is unusual for a real bank, so the dataset may have been prepared or simplified.
- Groups with 3-4 products are small, so their churn rates are less reliable.

---

## 👤 Author

**Seif Mohamed Samir** · Data Analyst · Cairo, Egypt

[![GitHub](https://img.shields.io/badge/GitHub-SeiifSamiir-181717?style=flat-square&logo=github)](https://github.com/SeiifSamiir)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Seif%20Samir-0A66C2?style=flat-square&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/seif-samir-4925b3249/)

<div align="center">⭐ If you found this project useful, give it a star.</div>
