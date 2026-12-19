-- Active: 1797596449188@@127.0.0.1@3306@datawarehouseanalytics
/* =============================================================
Create Database and Schemas
=============================================================
Script Purpose:
This script creates a new database named 'DataWarehouseAnalytics' after checking if it already exists.
If the database exists, it is dropped and recreated. Additionally, this script creates a schema called gold
WARNING:
Running this script will drop the entire 'DataWarehouseAnalytics' database if it exists.
All data in the database will be permanently deleted. Proceed with caution
and ensure you have proper backups before running this script.
*/
-- Drop and recreate the 'DataWarehouseAnalytics' database
DROP DATABASE IF EXISTS DataWarehouseAnalytics;

-- Create the 'DataWarehouseAnalytics' database
CREATE DATABASE IF NOT EXISTS DataWarehouseAnalytics;

USE DataWarehouseAnalytics;

-- Create Schemas
CREATE TABLE IF NOT EXISTS DataWarehouseAnalytics.dim_customers(
    customer_key INT,
    customer_id INT,
    customer_number VARCHAR(50),
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    country VARCHAR(50),
    marital_status VARCHAR(50),
    gender VARCHAR(50),
    birthdate DATE,
    create_date DATE
);


CREATE TABLE IF NOT EXISTS DataWarehouseAnalytics.dim_products(
    product_key INT,
    product_id INT,
    product_number VARCHAR(50),
    product_name VARCHAR(50),
    category_id VARCHAR(50),
    category VARCHAR(50),
    subcategory VARCHAR(50),
    maintenance VARCHAR(50),
    cost INT,
    product_line VARCHAR(50),
    start_date DATE
);


CREATE TABLE IF NOT EXISTS DataWarehouseAnalytics.fact_sales(
    order_number VARCHAR(50),
    product_key INT,
    customer_key INT,
    order_date DATE,
    shipping_date DATE,
    due_date DATE,
    sales_amount INT,
    quantity TINYINT,
    price INT
);


TRUNCATE TABLE DataWarehouseAnalytics.dim_customers;

LOAD DATA LOCAL INFILE "C:/Users/navee/Downloads/sql-data-analytics/datasets/dim_customers.csv"
INTO TABLE DataWarehouseAnalytics.dim_customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


TRUNCATE TABLE datawarehouseanalytics.dim_products;

LOAD DATA LOCAL INFILE "C:/Users/navee/Downloads/sql-data-analytics/datasets/dim_products.csv"
INTO TABLE DataWarehouseAnalytics.dim_products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

TRUNCATE TABLE datawarehouseanalytics.fact_sales;

LOAD DATA LOCAL INFILE "C:/Users/navee/Downloads/sql-data-analytics/datasets/fact_sales.csv"
INTO TABLE datawarehouseanalytics.fact_sales
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

