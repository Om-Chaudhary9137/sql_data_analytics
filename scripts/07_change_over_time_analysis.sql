/*
===============================================================================
Change Over Time Analysis
===============================================================================
Purpose:
    - To track trends, growth, and changes in key metrics over time.
    - For time-series analysis and identifying seasonality.
    - To measure growth or decline over specific periods.

SQL Functions Used:
    - Date Functions: DATEPART(), DATETRUNC()= DATE_FORMAT(order_date, '%Y-%m-01'), FORMAT() = DATE_FORMAT(order_date, '%Y-%b')
    - Aggregate Functions: SUM(), COUNT(), AVG()
===============================================================================
*/

-- Analyse sales performance over time
-- Quick Date Functions
SELECT
    YEAR(order_date) AS order_year,
    MONTH(order_date) AS order_month,
    SUM(sales_amount) AS total_sales,
    COUNT(DISTINCT customer_key) AS total_customer,
    SUM(quantity) AS total_quantity
FROM datawarehouseanalytics.fact_sales
WHERE order_date IS NOT NULL 
  AND YEAR(order_date) > 0
  AND MONTH(order_date) > 0
GROUP BY order_year, order_month
ORDER BY order_year, order_month;


-- DATETRUNCATE
SELECT
    CAST(DATE_FORMAT(order_date, '%Y-%m-01') AS DATE) AS order_date,
    SUM(sales_amount) AS total_sales,
    COUNT(DISTINCT customer_key) AS total_customers,
    SUM(quantity) AS total_quantity
FROM datawarehouseanalytics.fact_sales
WHERE order_date IS NOT NULL
    AND YEAR(order_date) > 0
    AND MONTH(order_date) > 0
GROUP BY
    CAST(DATE_FORMAT(order_date, '%Y-%m-01') AS DATE)
ORDER BY
    CAST(DATE_FORMAT(order_date, '%Y-%m-01') AS DATE);


-- FORMAT()
SELECT
    DATE_FORMAT(order_date, '%Y-%b') AS order_date,
    SUM(sales_amount) AS total_sales,
    COUNT(DISTINCT customer_key) AS total_customers,
    SUM(quantity) AS total_quantity
FROM datawarehouseanalytics.fact_sales
WHERE order_date IS NOT NULL
    AND YEAR(order_date) > 0
    AND MONTH(order_date) > 0
GROUP BY DATE_FORMAT(order_date, '%Y-%b')
ORDER BY DATE_FORMAT(order_date, '%Y-%b');

