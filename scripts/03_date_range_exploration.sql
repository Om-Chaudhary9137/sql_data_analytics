/*
===============================================================================
Date Range Exploration
===============================================================================
Purpose:
    - To determine the temporal boundaries of key data points.
    - To understand the range of historical data.

SQL Functions Used:
    - MIN(), MAX(), TIMESTAMPDIFF(), NOW()
===============================================================================
*/

-- Select the target database
USE DataWarehouseAnalytics;

-- Determine the first and last order date and the total duration in months
SELECT
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    TIMESTAMPDIFF(MONTH,MIN(order_date), MAX(order_date)) AS order_range_month
FROM datawarehouseanalytics.fact_sales
WHERE order_date IS NOT NULL AND order_date >= '1000-01-01';


-- Find the youngest and oldest customer based on birthdate
SELECT
    MIN(birthdate) AS oldest_birthday,
    TIMESTAMPDIFF(YEAR, MIN(birthdate), NOW()) AS oldest_age,
    MAX(birthdate) AS youngest_birthday,
    TIMESTAMPDIFF(YEAR, MAX(birthdate), NOW()) AS youngest_age
FROM datawarehouseanalytics.dim_customers
WHERE birthdate IS NOT NULL AND birthdate >= '1000-01-01'


