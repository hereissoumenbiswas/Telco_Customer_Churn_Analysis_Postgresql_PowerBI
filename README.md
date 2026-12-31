# Telco Customer Churn Analysis (SQL + Power BI)

> Churn drivers, customer profile, contract, billing, tenure and risk-score analytics on 7,043 telecom customers.

**Who leaves, why they leave, and who may leave next?**
This project cleans and analyses a telecom customer dataset in PostgreSQL, builds a simple risk score in SQL, and shows the results in a 6-page Power BI dashboard.

## Key Results

| Measure | Result |
| --- | --- |
| Customers analysed | 7,043 |
| Customers who left (churn rate) | 1,869 (**26.54%**) |
| Monthly revenue lost | 139,130.85 (30.5% of all monthly revenue) |
| Churn: month-to-month vs two-year contract | 42.71% vs 2.83% |
| Churn in the first year | 47.44% |
| Churn of High-risk customers (risk score) | 58.1%, about 2.2 times the average |
| Active high-risk customers | 692 |
| Monthly revenue at risk | 52,728.85 |

## Business Problem

The business has customer data but does not know:

1. how many customers leave, and how much revenue it loses
2. which types of customers leave most
3. whether contract, payment method or price drives churn
4. whether services and length of stay affect churn
5. which current customers may leave soon
6. what to do to reduce churn

## Dataset

- **Name:** Telco Customer Churn (IBM sample dataset, also on Kaggle). Source: [[IBM telco-customer-churn-on-icp4d](https://github.com/IBM/telco-customer-churn-on-icp4d)](https://www.kaggle.com/datasets/yeanzc/telco-customer-churn-ibm-dataset)
- **Size:** 7,043 customers, 21 columns
- **Target column:** `Churn` (Yes or No)
- **Notes:**
  - It describes a **fictional** telecom company, so the figures are not real company money.
  - The currency is not stated in the dataset.
  - `SeniorCitizen` is stored as 0 and 1.
  - 11 customers have a blank `TotalCharges`. All 11 are new customers with tenure 0.
  - There is no date column, so trends over time cannot be shown.

## Tools

- PostgreSQL and pgAdmin
- Power BI Desktop
- GitHub

## Project Structure

```
telco-customer-churn-analysis/
├── README.md
├── data/
│   └── README.md                       (where to put the CSV)
├── sql/
│   ├── 01_setup_raw.sql                create the raw table
│   ├── 02_clean.sql                    clean table and helper columns
│   ├── 03_data_checks.sql              data quality checks
│   ├── 04_analysis.sql                 questions for dashboard Pages 1-4
│   ├── 05_risk_score.sql               build the risk score
│   ├── 06_validation_and_actions.sql   check the score, Pages 5-6
│   └── 07_recommendation_support.sql   numbers behind the recommendations
├── powerbi/
│   ├── README.md                       how to open and connect the dashboard
│   └── measures.md                     all DAX measures
├── images/
│   └── README.md                       screenshot names
└── docs/
    └── README.md                       BRD and project report
```

## How the Project Works

1. **Load raw data.** All 21 columns are imported as text first, so blank values cannot break the import. The raw table is never changed.
2. **Check the data.** 7,043 rows, 7,043 unique customers, 11 blank `TotalCharges`.
3. **Clean the data.** A clean table is built with the right data types and helper columns.
4. **Analyse.** SQL queries answer the business questions page by page.
5. **Score the risk.** Each customer gets points, then a level: Low, Medium or High.
6. **Check the score.** The score is compared with who really left.
7. **Build the dashboard.** Six Power BI pages are built from the final table.
8. **Match the numbers.** Key numbers in SQL and Power BI are compared and match.

### Data cleaning log

1. All columns were imported as text first, then converted.
2. The 11 blank `TotalCharges` values (all tenure 0) were set to NULL, not guessed.
3. Data types were fixed: whole numbers, decimals and text.
4. No duplicate customers were found.
5. Helper columns were added: `churn_flag`, `tenure_group`, `senior_label`, `charge_band`, `addon_count`.

## Risk Score

Each customer gets points from three factors. The total is between 0 and 8.

| Factor | Rule | Points |
| --- | --- | --- |
| Contract | Month-to-month / One year / Two year | 3 / 1 / 0 |
| Tenure group | 0-12 / 13-24 / 25-48 / 49+ months | 3 / 2 / 1 / 0 |
| Monthly charges | 70 or more / 50 to 69.99 / under 50 | 2 / 1 / 0 |

**High** = 7 or 8 points, **Medium** = 4 to 6, **Low** = 0 to 3.

| Risk level | Customers | Churn rate |
| --- | --- | --- |
| High | 1,650 | 58.06% |
| Medium | 2,654 | 28.52% |
| Low | 2,739 | 5.62% |

- 58.1% of High-risk customers really left. The High group catches 51.3% of all customers who left.
- High starts at 7 because a cut-off of 6 would flag 3,117 customers (44% of everyone), which is too many to contact.

## Dashboard

| Page | Question it answers |
| --- | --- |
| 1. Overview | How many customers leave and how much revenue is lost? |
| 2. Customer Profile | Which types of customers leave most? |
| 3. Contract and Billing | Do contract, payment method and price affect churn? |
| 4. Services and Tenure | Do services and length of stay affect churn? |
| 5. Risk Segments | Who is at risk, and does the score work? |
| 6. Actions | Who should we contact first, and what is the benefit? |

![Page 1 - Overview](https://github.com/hereissoumenbiswas/Telco_Customer_Churn_Analysis_Postgresql_PowerBI/blob/main/dashboard_screenshots/01_Executive_Summary.png)
![Page 2 - Customer Profile](https://github.com/hereissoumenbiswas/Telco_Customer_Churn_Analysis_Postgresql_PowerBI/blob/main/dashboard_screenshots/02_Customer_Profile.png)
![Page 3 - Contract and Billing](https://github.com/hereissoumenbiswas/Telco_Customer_Churn_Analysis_Postgresql_PowerBI/blob/main/dashboard_screenshots/03_Contract%20and%20Billing.png)
![Page 4 - Services and Tenure](https://github.com/hereissoumenbiswas/Telco_Customer_Churn_Analysis_Postgresql_PowerBI/blob/main/dashboard_screenshots/04_Services%20and%20Tenure.png)
![Page 5 - Risk Segments](https://github.com/hereissoumenbiswas/Telco_Customer_Churn_Analysis_Postgresql_PowerBI/blob/main/dashboard_screenshots/05_Risk_Segments.png)
![Page 6 - Actions]((https://github.com/hereissoumenbiswas/Telco_Customer_Churn_Analysis_Postgresql_PowerBI/blob/main/dashboard_screenshots/06_Actions.png))

## Key Findings

- **Contract is the strongest driver:** month-to-month 42.71%, one year 11.27%, two year 2.83%.
- **The first year is the danger zone:** 47.44% churn in months 0-12, falling to 9.51% after 49 months.
- **Payment method matters:** electronic check 45.29%, other methods 15.24% to 19.11%.
- **Leavers pay more:** 74.44 a month on average, against 61.27 for customers who stay.
- **Seniors churn more:** 41.68% against 23.61%. They are 16.2% of customers but 27.61% of lost revenue.
- **Fiber optic churns more than DSL** (41.89% against 18.96%), at every tenure stage.
- **Support services go with lower churn:** about 15% with tech support or online security, about 42% without. This is a link, not proof of cause.
- **All 692 active high-risk customers are on month-to-month contracts:** 472 in their first year and 220 in months 13 to 24.

## Recommendations

| # | Action | Why |
| --- | --- | --- |
| 1 | Move month-to-month customers to one or two year contracts with a discount | Churn is 42.71% against 2.83% for two year |
| 2 | Reward automatic payment by bank transfer or card | Electronic check churns 45.29% |
| 3 | Look after new customers in their first year | First-year churn is 47.44% |
| 4 | Pilot a free trial of tech support and online security | Internet customers with neither churn 48.96% |
| 5 | Review fiber optic price and service quality | Fiber churns 41.89% against 18.96% for DSL |

**Next step:** contact the 692 high-risk customers first, keep a similar group uncontacted, and compare churn after 3 months. A 5 point fall in churn would save about 352 customers and about 26,215 a month.

## Limitations

- The risk score is a simple rule, not a machine-learning model.
- The cut-offs were chosen and checked on the same data, so the accuracy is a good guide, not a guarantee.
- The results show links, not causes.
- The dataset is a sample from a fictional company, and the currency is not stated.
- There is no date column, so churn over time cannot be shown.
- The what-if result assumes saved customers pay the average amount (74.44 a month).

## Future Work

- Build a machine-learning model (for example logistic regression) and compare it with the SQL risk score.
- Add date-based data to track churn month by month.
- Test the recommended offers with a small pilot group, and compare the offer cost with the revenue saved.
- Repeat the analysis on real company data.

## Author

**Soumen Biswas**
(Data Science graduate, Data Science and Analytics Intern at Zidio Development)

Developed as part of a data science and analytics internship project with Zidio Development (Month Two).

- GitHub: (https://github.com/hereissoumenbiswas)
- LinkedIn: (https://www.linkedin.com/in/hereissoumenbiswas/)
























