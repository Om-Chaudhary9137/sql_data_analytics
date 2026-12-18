/*
===============================================================================
Database Exploration
===============================================================================
Purpose:
    - To explore the structure of the database, including the list of tables and their schemas.
    - To inspect the columns and metadata for specific tables.

Table Used:
    - INFORMATION_SCHEMA.TABLES
    - INFORMATION_SCHEMA.COLUMNS
===============================================================================
*/

-- Select the target database
USE DataWarehouseAnalytics;

SELECT DATABASE();

-- Retrieve a list of all tables and their types in the current database
-- Retrieve a list of all tables in the database

SELECT
    TABLE_CATALOG,
    TABLE_SCHEMA,
    TABLE_NAME,
    TABLE_TYPE
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'datawarehouseanalytics'
ORDER BY TABLE_NAME;

-- Retrieve all columns and metadata for a specific table (dim_customers)
-- Retrieve all columns for a specific table (dim_customers)

SELECT
    `COLUMN_NAME`,
    `DATA_TYPE`,
    `IS_NULLABLE`,
    `CHARACTER_MAXIMUM_LENGTH`
FROM INFORMATION_SCHEMA.COLUMNS
WHERE `TABLE_SCHEMA` = 'datawarehouseanalytics'
AND `TABLE_NAME` = 'dim_customers'
ORDER BY `ORDINAL_POSITION`;

SELECT
    `COLUMN_NAME`,
    `DATA_TYPE`,
    `IS_NULLABLE`,
    `CHARACTER_MAXIMUM_LENGTH`
FROM INFORMATION_SCHEMA.COLUMNS
WHERE `TABLE_SCHEMA` = 'datawarehouseanalytics'
AND `TABLE_NAME` = 'dim_products'
ORDER BY `ORDINAL_POSITION`

SELECT
    `COLUMN_NAME`,
    `DATA_TYPE`,
    `IS_NULLABLE`,
    `CHARACTER_MAXIMUM_LENGTH`
FROM INFORMATION_SCHEMA.COLUMNS
WHERE `TABLE_SCHEMA` = 'datawarehouseanalytics'
AND `TABLE_NAME` = 'fact_sales'
ORDER BY `ORDINAL_POSITION`

