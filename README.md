# Data Warehouse and Analytics Project

Welcome to my **Data Warehouse and Analytics Project** repository! 🚀
This project demonstrates a complete data warehousing and analytics solution — from building a data warehouse to generating actionable insights. Built as a portfolio project, it highlights industry best practices in data engineering and analytics.

---

## 🏗️ Data Architecture

The data architecture for this project follows the **Medallion Architecture**, with **Bronze**, **Silver**, and **Gold** layers:

<img width="1107" height="667" alt="Data Architecture" src="https://github.com/user-attachments/assets/c34e37d3-6cc3-4b83-893e-373e43c9900d" />


1. **Bronze Layer**: Stores raw data as-is from source systems. Data is ingested from CSV files into a PostgreSQL database.
2. **Silver Layer**: Includes data cleansing, standardization, and normalization to prepare data for analysis.
3. **Gold Layer**: Houses business-ready data modeled into a star schema for reporting and analytics.

---


## 📖 Project Overview

This project involves:

1. **Data Architecture**: Designing a modern data warehouse using Medallion Architecture (Bronze, Silver, Gold layers).
2. **ETL Pipelines**: Extracting, transforming, and loading data from source systems into the warehouse.
3. **Data Modeling**: Developing fact and dimension tables optimized for analytical queries.
4. **Analytics & Reporting**: Creating SQL-based reports and dashboards for actionable insights.

🎯 This repository demonstrates practical skills in:
- SQL Development
- Data Architecture
- Data Engineering
- ETL Pipeline Development
- Data Modeling
- Data Analytics

---

## 🚀 Project Requirements

### Building the Data Warehouse (Data Engineering)

#### Objective
Develop a modern data warehouse using PostgreSQL to consolidate sales data, enabling analytical reporting and informed decision-making.

#### Specifications
- **Data Sources**: Import data from two source systems (ERP and CRM), provided as CSV files.
- **Data Quality**: Cleanse and resolve data quality issues prior to analysis.
- **Integration**: Combine both sources into a single, user-friendly data model designed for analytical queries.
- **Scope**: Focus on the latest dataset only; historization of data is not required.
- **Documentation**: Provide clear documentation of the data model to support both business stakeholders and analytics teams.

---

### BI: Analytics & Reporting (Data Analysis)

#### Objective
Develop SQL-based analytics to deliver detailed insights into:
- **Customer Behavior**
- **Product Performance**
- **Sales Trends**

These insights empower stakeholders with key business metrics, enabling strategic decision-making.

---
---

## 🛠️ Tools Used

- **PostgreSQL** — hosting the data warehouse
- **pgAdmin** — database management and querying
- **DrawIO** — architecture and data flow diagrams
- **Git & GitHub** — version control

---

## 👤 About Me

**Riteek Sonawane**
Data & Business Analyst | 3+ years of experience in analytics, data modeling, and BI development
