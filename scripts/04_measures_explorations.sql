-- Active: 1797596449188@@127.0.0.1@3306@mysql
/*
===============================================================================
Measures Exploration (Key Metrics) (MySQL)
===============================================================================
Purpose:
    - To calculate aggregated metrics (e.g., totals, averages) for quick insights.
    - To identify overall trends or spot anomalies.

SQL Functions Used:
    - COUNT(), SUM(), AVG()
===============================================================================
*/

-- Select the target database
USE DataWarehouseAnalytics;

-- Find the Total Sales
SELECT
    SUM(sales_amount) AS total_sales
FROM datawarehouseanalytics.fact_sales;


-- Find how many items are sold
SELECT
    SUM(quantity) AS total_quantity
FROM datawarehouseanalytics.fact_sales;

-- Find the average selling price
SELECT
    ROUND(AVG(price), 0) AS avg_price
FROM datawarehouseanalytics.fact_sales;

-- Find the Total number of Orders
SELECT
    COUNT(order_number) AS total_order,
    COUNT(DISTINCT order_number) AS distinct_total_order
FROM datawarehouseanalytics.fact_sales;

-- Find the total number of products
SELECT
    COUNT(product_name) AS total_product,
    COUNT(DISTINCT product_name) AS distinct_total_product
FROM datawarehouseanalytics.dim_products;

-- Find the total number of customers
SELECT
    COUNT(customer_key) AS total_customer
FROM datawarehouseanalytics.dim_customers;

-- Find the total number of customers that has placed an order
SELECT
    COUNT(customer_key) AS total_customer
FROM datawarehouseanalytics.fact_sales;

-- Generate a Report that shows all key metrics of the business
SELECT
    'Total Customers' AS measure_name,
    ROUND(COUNT(customer_key), 0) AS measure_value
FROM datawarehouseanalytics.dim_customers
UNION ALL
SELECT
    'Total Products',
    ROUND(COUNT(DISTINCT product_name), 0)
FROM datawarehouseanalytics.dim_products
UNION ALL
SELECT
    'Total Orders',
    ROUND(COUNT(DISTINCT order_number), 0)
FROM datawarehouseanalytics.fact_sales
UNION ALL
SELECT
    'Average Price',
    ROUND(AVG(price), 0)
FROM datawarehouseanalytics.fact_sales
UNION ALL
SELECT
    'Total Quantity',
    ROUND(SUM(quantity), 0)
FROM datawarehouseanalytics.fact_sales
UNION ALL
SELECT
    'Total Sales',
    ROUND(SUM(sales_amount), 0)
FROM datawarehouseanalytics.fact_sales;
