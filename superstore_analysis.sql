-- =====================================================================
-- Project: Sales & Profit Performance Analysis (Sample Superstore)
-- Author: Data Analyst Portfolio Project
-- Database: MySQL 8.0
-- =====================================================================

-- ---------------------------------------------------------------------
-- PHASE 1 & 2: DATABASE & TABLE CREATION
-- ---------------------------------------------------------------------

CREATE DATABASE IF NOT EXISTS superstore_db;
USE superstore_db;

DROP TABLE IF EXISTS superstore_sales;

CREATE TABLE superstore_sales (
    row_id INT,
    order_id VARCHAR(25),
    order_date VARCHAR(20),
    ship_date VARCHAR(20),
    ship_mode VARCHAR(25),
    customer_id VARCHAR(25),
    customer_name VARCHAR(100),
    segment VARCHAR(50),
    country VARCHAR(50),
    city VARCHAR(50),
    state VARCHAR(50),
    postal_code VARCHAR(20),
    region VARCHAR(25),
    product_id VARCHAR(25),
    category VARCHAR(50),
    sub_category VARCHAR(50),
    product_name VARCHAR(255),
    sales DECIMAL(10, 4),
    quantity INT,
    discount DECIMAL(5, 2),
    profit DECIMAL(10, 4)
);

-- Note: Import 'Sample - Superstore.csv' using MySQL Workbench Table Data Import Wizard.

-- ---------------------------------------------------------------------
-- PHASE 3: DATA CLEANING & TYPE CONVERSION
-- ---------------------------------------------------------------------

-- Check Row Count (Must be 9,994)
SELECT COUNT(*) AS total_imported_rows FROM superstore_sales;

-- Check for NULL Values across critical keys
SELECT 
    COUNT(*) AS total_rows,
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS null_order_ids,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS null_customer_ids,
    SUM(CASE WHEN sales IS NULL THEN 1 ELSE 0 END) AS null_sales,
    SUM(CASE WHEN profit IS NULL THEN 1 ELSE 0 END) AS null_profits
FROM superstore_sales;

-- Check for Duplicate Primary Keys
SELECT row_id, COUNT(*) 
FROM superstore_sales 
GROUP BY row_id 
HAVING COUNT(*) > 1;

-- Convert VARCHAR Dates to True SQL DATE
SET SQL_SAFE_UPDATES = 0;

UPDATE superstore_sales
SET 
    order_date = STR_TO_DATE(order_date, '%c/%e/%Y'),
    ship_date = STR_TO_DATE(ship_date, '%c/%e/%Y');

ALTER TABLE superstore_sales
MODIFY COLUMN order_date DATE,
MODIFY COLUMN ship_date DATE;

SET SQL_SAFE_UPDATES = 1;

-- Validate Business Integrity (Check for negative shipping days)
SELECT COUNT(*) AS invalid_shipping_dates
FROM superstore_sales
WHERE ship_date < order_date;

-- ---------------------------------------------------------------------
-- PHASE 4: BUSINESS ANALYSIS QUERIES
-- ---------------------------------------------------------------------

-- 1. Executive Overview: Total Sales, Total Profit & Margin
SELECT 
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS overall_profit_margin_pct
FROM superstore_sales;

-- 2. Total Volume: Orders, Customers, Units Sold
SELECT 
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(quantity) AS total_units_sold
FROM superstore_sales;

-- 3. Average Order Value (AOV)
SELECT 
    ROUND(SUM(sales) / COUNT(DISTINCT order_id), 2) AS avg_order_value
FROM superstore_sales;

-- 4. Sales and Profit by Category
SELECT 
    category,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY category
ORDER BY total_sales DESC;

-- 5. Sub-Category Performance (Identifying Loss Leaders)
SELECT 
    category,
    sub_category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY category, sub_category
ORDER BY total_profit ASC;

-- 6. Top 10 Revenue-Generating Products
SELECT 
    product_name,
    category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM superstore_sales
GROUP BY product_name, category
ORDER BY total_sales DESC
LIMIT 10;

-- 7. Top 10 Worst Loss-Making Products
SELECT 
    product_name,
    category,
    sub_category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_loss
FROM superstore_sales
GROUP BY product_name, category, sub_category
HAVING total_loss < 0
ORDER BY total_loss ASC
LIMIT 10;

-- 8. Regional Revenue & Profit Contribution
SELECT 
    region,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY region
ORDER BY total_sales DESC;

-- 9. Top 10 Customers by Revenue vs Profitability
SELECT 
    customer_name,
    segment,
    COUNT(DISTINCT order_id) AS orders_placed,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM superstore_sales
GROUP BY customer_name, segment
ORDER BY total_sales DESC
LIMIT 10;

-- 10. Performance by Customer Segment
SELECT 
    segment,
    COUNT(DISTINCT customer_id) AS customer_count,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY segment
ORDER BY total_sales DESC;

-- 11. Yearly Sales and Profit Trajectory
SELECT 
    YEAR(order_date) AS order_year,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY YEAR(order_date)
ORDER BY order_year ASC;

-- 12. Monthly Seasonality Trend
SELECT 
    MONTH(order_date) AS month_num,
    MONTHNAME(order_date) AS month_name,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM superstore_sales
GROUP BY MONTH(order_date), MONTHNAME(order_date)
ORDER BY month_num ASC;

-- 13. Shipping Mode Utilization & Average Delivery Days
SELECT 
    ship_mode,
    COUNT(*) AS total_shipments,
    ROUND((COUNT(*) / (SELECT COUNT(*) FROM superstore_sales)) * 100, 2) AS shipment_percentage,
    ROUND(AVG(DATEDIFF(ship_date, order_date)), 1) AS avg_delivery_days
FROM superstore_sales
GROUP BY ship_mode
ORDER BY total_shipments DESC;

-- 14. Discount Impact Analysis (Evidence of Margin Erosion)
SELECT 
    CASE 
        WHEN discount = 0 THEN 'No Discount (0%)'
        WHEN discount <= 0.20 THEN 'Low Discount (1-20%)'
        WHEN discount <= 0.50 THEN 'Medium Discount (21-50%)'
        ELSE 'Heavy Discount (>50%)'
    END AS discount_tier,
    COUNT(*) AS total_items,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS profit_margin_pct
FROM superstore_sales
GROUP BY discount_tier
ORDER BY profit_margin_pct DESC;
