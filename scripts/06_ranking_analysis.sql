/*
===============================================================================
Ranking Analysis
===============================================================================
Purpose:
    - To rank items (e.g., products, customers) based on performance or other metrics.
    - To identify top performers or laggards.

SQL Functions Used:
    - Window Ranking Functions: RANK(), DENSE_RANK(), ROW_NUMBER(), TOP
    - Clauses: GROUP BY, ORDER BY
===============================================================================
*/

-- Which 5 products Generating the Highest Revenue?
-- Simple Ranking
SELECT
    pr.product_name,
    SUM(f.sales_amount) AS total_revenue
FROM datawarehouseanalytics.fact_sales f
LEFT JOIN datawarehouseanalytics.dim_products pr
ON f.product_key = pr.product_key 
GROUP BY pr.product_name
ORDER BY total_revenue DESC
LIMIT 5;

-- Complex but Flexibly Ranking Using Window Functions
SELECT *
FROM (
    SELECT
        pr.product_name,
        SUM(f.sales_amount) AS total_revenue,
        RANK() OVER(ORDER BY SUM(f.sales_amount) DESC) AS ranked_products
    FROM datawarehouseanalytics.fact_sales f
    LEFT JOIN datawarehouseanalytics.dim_products pr
    ON f.product_key = pr.product_key
    GROUP BY pr.product_name
    -- LIMIT 5
) AS ranked_products
WHERE ranked_products <= 5;

-- What are the 5 worst-performing products in terms of sales?
SELECT
    pr.product_name,
    SUM(f.sales_amount) AS total_revenue
FROM datawarehouseanalytics.fact_sales f
LEFT JOIN datawarehouseanalytics.dim_products pr
ON f.product_key = pr.product_key 
GROUP BY pr.product_name
ORDER BY total_revenue 
LIMIT 5;

-- Find the top 10 customers who have generated the highest revenue
SELECT
    cu.customer_key,
    cu.first_name,
    cu.last_name,
    SUM(f.sales_amount) AS total_revenue
FROM datawarehouseanalytics.fact_sales f   
LEFT JOIN datawarehouseanalytics.dim_customers cu
ON f.customer_key = cu.customer_key
GROUP BY cu.customer_key, cu.first_name, cu.last_name
ORDER BY total_revenue DESC
LIMIT 10;

-- The 3 customers with the fewest orders placed
SELECT
    cu.customer_key,
    cu.first_name,
    cu.last_name,
    COUNT(DISTINCT f.order_number) AS total_orders
FROM datawarehouseanalytics.fact_sales f
LEFT JOIN datawarehouseanalytics.dim_customers cu
ON f.customer_key = cu.customer_key
GROUP BY cu.customer_key, cu.first_name, cu.last_name
ORDER BY total_orders ASC, cu.customer_key ASC
LIMIT 3;

