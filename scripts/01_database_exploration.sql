/*
===============================================================================
Database Exploration
===============================================================================
Purpose:
    - To explore the structure of the database, including the list of tables and their types.
    - To inspect the columns, data types, and metadata for specific tables.

Commands Used:
    - SHOW FULL TABLES
    - DESCRIBE
===============================================================================
*/

-- Select the target database
USE DataWarehouseAnalytics;

-- Retrieve a list of all tables and their types in the current database
SHOW FULL TABLES;

-- Retrieve all columns and metadata for a specific table (dim_customers)
DESCRIBE dim_customers;
DESCRIBE dim_products;
DESCRIBE fact_sales;