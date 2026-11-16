# Medallion Architecture Data Pipeline on Databricks

A complete Medallion Architecture (Bronze → Silver → Gold) implementation on Databricks using diverse data sources to produce an interactive dashboard addressing key business objectives.

## 📋 Table of Contents
- [Project Overview](#project-overview)
- [Data Sources](#data-sources--citation)
- [Business Objectives](#business-objectives)
- [Architecture](#architecture)
- [Pipeline Output](#pipeline-output-summary)
- [Dashboard Overview](#dashboard-overview)
- [Testability](#testability-demonstration)
- [Files Included](#files-included-in-submission)

## 🎯 Project Overview

This project integrates two intentionally diverse data sources to satisfy real-world data engineering requirements:

| Source | Type | Description |
|--------|------|-------------|
| **Source A** | CSV File | Superstore sales dataset uploaded into Databricks Volume |
| **Source B** | Cloud Database | Product information table (Neon Postgres) via Spark JDBC |

The final dashboard combines KPIs from both sources to deliver insights on **sales performance** and **product warranty behavior**.

## 📊 Data Sources & Citation

### Source A — Superstore CSV File
- **File:** Sample – Superstore.csv
- **Type:** Object storage (CSV)
- **Location:** Databricks Volume
- **Source:** [Kaggle - Superstore Sales Dataset](https://www.kaggle.com/datasets/aashwinkumar/superstore-sales-dataset)
- **License:** [GNU Lesser General Public License 3.0](http://www.gnu.org/licenses/lgpl-3.0.html)
- **Citation:** Superstore Sales Dataset by Aashwin Kumar (Kaggle)

### Source B — Product Info Table (Neon Postgres)
- **Table:** `product_info`
- **Type:** Cloud relational database
- **Access Method:** Spark JDBC
- **Citation:** Derived from Superstore product categories (allowed under "derived from dataset" exception)

> **Note:** No synthetic data was used except where permitted by the project brief.

## 🎯 Business Objectives

### Objective 1 — Sales Performance Analysis (CSV Source)
Analyzes the Superstore dataset for:
- Total sales by category
- Monthly sales trends
- Quantity sold
- Discount behavior

### Objective 2 — Product Warranty Insights (Postgres Source)
Analyzes the product_info table for:
- Average warranty months by category
- Warranty range (min–max)
- Product count by category

Both objectives are visualized together in the final dashboard.

## 🏗️ Architecture (Medallion Pipeline)

```
    Source A (CSV) ───────┐
                          │
                          ├──► BRONZE (raw Delta tables)
                          │
    Source B (Postgres) ──┘
                                  │
                                  ▼
                           SILVER (cleaned, typed,
                           deduplicated tables)
                                  │
                                  ▼
                           GOLD (business KPIs)
                                  │
                                  ▼
                      Databricks SQL Dashboard
```

### Bronze Layer
Raw ingestion of both sources

**Tables:**
- `superstore_proj.bronze.superstore_bronze`
- `superstore_proj.bronze.product_info_bronze`

### Silver Layer
Clean column types, remove duplicates, standardize schema

**Tables:**
- `superstore_proj.silver.superstore_silver`
- `superstore_proj.silver.product_info_silver`

### Gold Layer
Aggregated KPIs for dashboard

**Tables:**
- `superstore_proj.gold.sales_summary`
- `superstore_proj.gold.product_info_gold`

## 📈 Pipeline Output Summary

| Layer | Table | Description |
|-------|-------|-------------|
| Bronze | `superstore_bronze` | Raw CSV data |
| Bronze | `product_info_bronze` | Raw Postgres data |
| Silver | `superstore_silver` | Cleaned sales data |
| Silver | `product_info_silver` | Cleaned product info |
| Gold | `sales_summary` | Sales KPIs |
| Gold | `product_info_gold` | Warranty KPIs |

## 📊 Dashboard Overview

The final dashboard was created using **Databricks SQL + Genie** and includes:

### Visualizations
- 📈 Total Sales by Category
- 📅 Monthly Sales Trend
- 📦 Product Count by Category
- 🛡️ Average Warranty Months by Category
- 🔄 Warranty Range (Min–Max)
- 🎯 Combined KPI tiles

### Filters
- Category
- Region
- Order Date

### Data Sources
- `gold.sales_summary`
- `gold.product_info_gold`

The dashboard updates automatically when the Gold tables refresh.

## ✅ Testability Demonstration

To demonstrate that new data dynamically updates the dashboard:

### Step 1 — Insert New Row into Postgres
```sql
INSERT INTO product_info VALUES ('P-021', 'Technology', 72);
```

### Step 2 — Re-run Bronze → Silver → Gold Pipeline

### Step 3 — Refresh Dashboard

**Results:**
- Product count in Technology category increased
- Average warranty KPI updated
- ✅ Pipeline is dynamic and responsive to new data

## 📁 Files Included in Submission

| File | Description |
|------|-------------|
| `notebooks/bronze_silver_gold.ipynb` | Full pipeline implementation |
| `prompts.txt` | All AI prompts used (required) |
| `docs/` | Screenshots of data sources, tables, and dashboard |
| `README.md` | This documentation file |

## ✨ Key Features

✅ Integration of two diverse data sources  
✅ Complete Medallion Architecture pipeline  
✅ Dynamic dashboard powered by Gold tables  
✅ Working testability scenario  
✅ Proper data citation and AI prompt documentation  

## 📝 Conclusion

This project successfully demonstrates:
- **Data Integration:** Multiple diverse data source types
- **Data Architecture:** Complete Medallion Architecture implementation
- **Analytics:** Dynamic dashboard with real-time insights
- **Testing:** Responsive pipeline that reflects data changes
- **Documentation:** Comprehensive citation and prompt tracking

## 📜 License Information

**Superstore Sales Dataset License:** [GNU Lesser General Public License 3.0](http://www.gnu.org/licenses/lgpl-3.0.html)

- The Superstore Sales Dataset is available under the GNU Lesser General Public License 3.0 (LGPL 3.0)
- Dataset Source: [Kaggle - Superstore Sales Dataset](https://www.kaggle.com/datasets/aashwinkumar/superstore-sales-dataset)
- This means you are free to use, modify, and distribute the dataset with proper attribution
- You must include a copy of the license and notice of modifications if made
- For complete license terms, refer to the [GNU LGPL 3.0](http://www.gnu.org/licenses/lgpl-3.0.html)

---

**Last Updated:** 2026-06-22
