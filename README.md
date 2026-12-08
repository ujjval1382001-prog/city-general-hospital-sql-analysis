# 🏥 City General Hospital – Healthcare Operations & Revenue Analytics (MySQL)

## 📌 Project Overview
An end-to-end SQL analytics case study exploring hospital operations, revenue leakage, treatment utilization, and patient churn risk across a relational healthcare database (`patients`, `doctors`, `appointments`, `treatments`, and `billing`).

## 🎯 Business Problems Addressed
- **Revenue Leakage & Payment Risk:** Quantified unrealized revenue across `Paid` ($173.4K), `Pending` ($184.6K), and `Failed` ($193.2K) billing statuses and checked for unbilled treatments.
- **Procedure Demand Analysis:** Ranked treatments by volume using window functions (`RANK() OVER()`), identifying Chemotherapy (49) and X-Ray (41) as top-utilized services.
- **High-Risk Patient Segmentation:** Built a multi-factor Common Table Expression (`patient_risk`) flagging 48 patients with >180 days of inactivity, ≥2 drop-offs, or pending payments.
- **Automated Reporting Layer:** Engineered a reusable `patient_360` database view consolidating total visits, realized spend, and last visit dates.

## 🛠️ SQL Techniques Used
- Multi-table `LEFT JOIN` & `INNER JOIN` gap analysis
- Common Table Expressions (`WITH`) & Conditional Aggregation (`CASE WHEN`)
- Window Functions (`RANK()`, `ROW_NUMBER()`)
- Statistical Outlier Detection (`AVG + 2 * STDDEV`)
- Database Views (`CREATE OR REPLACE VIEW`)

## 📂 Repository Files
- `case study.sql` – Complete SQL script organized into 8 analytical modules.
