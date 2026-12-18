/*
===============================================================================
Dimensions Exploration
===============================================================================
Purpose:
    - To explore the structure of dimension tables.
	
SQL Functions Used:
    - DISTINCT
    - ORDER BY
===============================================================================
*/

-- Select the target database
USE DataWarehouseAnalytics;

-- Retrieve a list of unique countries from which customers originate
SELECT DISTINCT
    country
FROM datawarehouseanalytics.dim_customers
ORDER BY country;

-- Retrieve a list of unique categories, subcategories, and products
SELECT DISTINCT
    category,
    subcategory,
    product_name
FROM datawarehouseanalytics.dim_products
ORDER BY category, subcategory, product_name;
