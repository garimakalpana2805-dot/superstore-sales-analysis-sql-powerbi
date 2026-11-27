# 📊 End-to-End Retail Sales & Profit Performance Dashboard
### Leveraging MySQL, Power Query, DAX, and Power BI Desktop for Strategic Retail Analytics

![MySQL](https://img.shields.io/badge/Database-MySQL%208.0-blue?style=for-the-badge&logo=mysql)
![Power BI](https://img.shields.io/badge/BI-Power%20BI%20Desktop-F2C811?style=for-the-badge&logo=powerbi)
![Power Query](https://img.shields.io/badge/ETL-Power%20Query-green?style=for-the-badge)
![DAX](https://img.shields.io/badge/Formulas-DAX-orange?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-lightgrey?style=for-the-badge)

---

## 📌 Executive Summary
In this project, I engineered an end-to-end business intelligence pipeline for a nationwide retail enterprise (**Sample Superstore**) that generated **$2.30 Million in gross revenue** across 4 years. Despite robust top-line revenue, the company suffered from an overall profit margin of only **12.47% ($286.4K)** due to severe margin leakage.

By ingesting, cleaning, and querying the data using **MySQL**, performing ETL in **Power Query**, and designing an executive-grade dashboard in **Power BI**, I identified the primary drivers of profit erosion—including a **$156K loss from excessive discounting** and chronic losses in specific furniture sub-categories.

---

## 🎯 Project Objectives
1. **Data Ingestion & Hygiene:** Build a structured relational database in MySQL, resolve data type discrepancies, audit NULLs and duplicates, and validate business integrity.
2. **SQL Business Exploration:** Formulate 18+ complex analytical queries using aggregates, conditional logic (`CASE WHEN`), window-level groupings, and subqueries.
3. **ETL & Data Modeling:** Cleanse and engineer features in Power Query, load into Power BI's VertiPaq engine, and build a star-schema-ready analytical model.
4. **DAX Calculations:** Author robust measures for dynamic business KPIs (Total Sales, Total Profit, Profit Margin %, AOV) with zero division-by-zero vulnerability (`DIVIDE()`).
5. **Interactive Visualization:** Develop an intuitive, modern executive dashboard featuring KPI cards, trend lines, categorical comparisons, and Top-N product analysis.
6. **Commercial Strategy:** Provide actionable, data-backed operational recommendations for C-suite decision-makers.

---

## 🛠️ Tech Stack & Tools Used
* **Database Engine:** MySQL Server 8.0 & MySQL Workbench
* **Query Language:** SQL (DDL, DML, Aggregations, Joins, Subqueries, Date Arithmetic)
* **ETL Engine:** Power Query (M Language)
* **Modeling & DAX:** Power BI VertiPaq In-Memory Engine, DAX Measures
* **Data Visualization:** Power BI Desktop
* **Source Dataset:** Sample Superstore Dataset (9,994 rows, 21 columns)

---

## 📂 Data Architecture & Granularity

* **Dataset Size:** 9,994 records | 21 dimensions and metrics
* **Data Granularity:** **Order Line-Item Level** (Each record represents an individual SKU purchased within an order).

### Key Dimensions & Metrics
| Dimension Group | Attributes |
| :--- | :--- |
| **Order Details** | `Order ID`, `Order Date`, `Ship Date`, `Ship Mode`, `Delivery Days` |
| **Customer Profiling** | `Customer ID`, `Customer Name`, `Segment` (*Consumer, Corporate, Home Office*) |
| **Geographic Hierarchy** | `Country`, `City`, `State`, `Postal Code`, `Region` (*West, East, Central, South*) |
| **Product Catalog** | `Product ID`, `Category`, `Sub-Category`, `Product Name` |
| **Financial Facts** | `Sales`, `Quantity`, `Discount`, `Profit` |

---

## 🔍 SQL Analytical Queries (Highlights)

All queries are documented in [`sql/superstore_analysis.sql`](./sql/superstore_analysis.sql). Below are key queries demonstrating technical proficiency:

### 1. Proof of the Discount Paradox (How Discounts Destroy Margin)
```sql
SELECT 
    CASE 
        WHEN discount = 0 THEN 'No Discount (0%)'
        WHEN discount <= 0.20 THEN 'Low Discount (1-20%)'
        WHEN discount <= 0.50 THEN 'Medium Discount (21-50%)'
        ELSE 'Heavy Discount (>50%)'
    END AS discount_tier,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS net_profit,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS margin_percentage
FROM superstore_sales
GROUP BY discount_tier
ORDER BY margin_percentage DESC;
```
* **Key Finding:** Orders with 0% discount earned a **30.1% margin**. Discounts over 50% yielded a **-83.8% catastrophic loss**, proving that aggressive discounting is the #1 profit killer.

### 2. Category Margin Disparity (The Furniture Trap)
```sql
SELECT 
    category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY category
ORDER BY total_sales DESC;
```
* **Key Finding:** While **Technology** (17.39% margin) and **Office Supplies** (17.04% margin) are strong profit centers, **Furniture** generated $742K in sales but earned **only 2.49% profit ($18.4K)** due to heavy losses in Tables (-$17.7K) and Bookcases (-$3.5K).

---

## 📈 Power BI DAX Measures

A dedicated `_Measures` table was implemented to optimize report performance and organization:

```dax
-- Total Revenue
Total Sales = SUM(superstore_sales[sales])

-- Net Profit
Total Profit = SUM(superstore_sales[profit])

-- Distinct Customer Orders
Total Orders = DISTINCTCOUNT(superstore_sales[order_id])

-- Unique Customers
Total Customers = DISTINCTCOUNT(superstore_sales[customer_id])

-- Average Order Value
Average Order Value = DIVIDE([Total Sales], [Total Orders], 0)

-- Overall Profit Margin
Profit Margin % = DIVIDE([Total Profit], [Total Sales], 0)
```

---

## 📊 Dashboard Visual Architecture

The dashboard is structured into a streamlined, uncluttered layout:
1. **Interactive Header & Slicers:** Year, Region, Category, and Customer Segment dropdown filters.
2. **Executive KPI Cards:** Instant visibility into **$2.30M Sales**, **$286.40K Profit**, **5,009 Orders**, and **793 Customers**.
3. **Monthly Sales Trend (Line Chart):** Visualizes 4-year seasonality, highlighting consistent Q4 demand surges (September–December).
4. **Sales Distribution by Region (Donut Chart):** Shows West (31.6%) and East (29.5%) dominating retail revenue.
5. **Sales vs. Profit by Category (Bar & Column Charts):** Immediately contrasts Technology's stellar profitability against Furniture's razor-thin margins.
6. **Top 10 Products by Revenue (Horizontal Bar Chart):** Utilizes dynamic **Top N** filtering driven by the Canon imageCLASS Copier ($61.6K).

*(Add dashboard screenshot here: `"D:\Data analysis\superstore_sales_analysis\Dashboard_overview.png"`)*

---

## 💡 Strategic Business Insights & Recommendations

### 1. Fix the Furniture Margin Bleed
* **Insight:** Furniture accounts for 32% of total revenue but produces only 6.4% of total profit, burdened by Tables (-$17.7K loss).
* **Recommendation:** Cap promotional discounts at 10% for furniture, pass bulky-item dimensional freight fees to customers, and rationalize chronic loss-making table SKUs.

### 2. Implement Discount Governance
* **Insight:** 1,871 transactions (18.7% of catalog sales) were sold at negative margins, generating **-$156,131 in cumulative losses**.
* **Recommendation:** Enforce system guardrails preventing discounts >20% without executive signoff. Pivot sales compensation from gross volume to gross margin dollars.

### 3. Overhaul Central Region Pricing & Shipping
* **Insight:** Central region margins (7.92%) are half of the West (14.94%). States like Texas (-$25.7K) and Ohio (-$17.0K) suffer severe losses.
* **Recommendation:** Establish regional Minimum Order Quantities (MOQ) for free shipping in Central states and recalibrate regional base pricing.

### 4. Transition Unprofitable VIP Accounts
* **Insight:** Top customer Sean Miller generated $25,043 in sales but produced a net loss of **-$1,980.74** due to heavily discounted hardware purchases.
* **Recommendation:** Assign dedicated B2B account managers to shift large buyers toward high-margin recurring consumables (toners, accessories, supplies).

### 5. Capitalize on Q4 Seasonality
* **Insight:** Q4 accounts for >40% of annual net income, driven by back-to-school and holiday shopping surges.
* **Recommendation:** Lock in supplier inventory contracts by August to avoid Q4 expedited freight costs and stockouts.

---

## 🚀 How to Replicate This Project Locally

1. **Clone the Repository:**
   ```bash
   git clone https://github.com/your-username/sales-analysis-sql-powerbi.git
   cd sales-analysis-sql-powerbi
   ```
2. **Set Up MySQL Database:**
   * Open MySQL Workbench.
   * Execute `sql/superstore_analysis.sql` to create database schema and load dataset.
3. **Open Power BI Dashboard:**
   * Open `reports/Superstore_Sales_Dashboard.pbix` in Power BI Desktop.
   * Refresh data connection if connected via MySQL, or use the pre-packaged CSV.

---

## 👤 Author
* **Project Lead:** Aspiring Data Analyst
* **GitHub:** [your-github-profile](https://github.com)
* **LinkedIn:** [your-linkedin-profile](https://linkedin.com)
