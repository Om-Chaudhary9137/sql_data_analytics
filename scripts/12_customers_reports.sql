/*
===============================================================================
Customer Report
===============================================================================
Purpose:
    - This report consolidates key customer metrics and behaviors

Highlights:
    1. Gathers essential fields such as names, ages, and transaction details.
	2. Segments customers into categories (VIP, Regular, New) and age groups.
    3. Aggregates customer-level metrics:
	   - total orders
	   - total sales
	   - total quantity purchased
	   - total products
	   - lifespan (in months)
    4. Calculates valuable KPIs:
	    - recency (months since last order)
		- average order value
		- average monthly spend
===============================================================================
*/

-- /*
===============================================================================
Customer Report
===============================================================================
Purpose:
    Consolidates key customer metrics and behaviors.

Highlights:
    1. Customer details and age groups
    2. VIP, Regular, New customer segmentation
    3. Total orders, sales, quantity and products
    4. Customer lifespan and recency
    5. Average order value and average monthly spend
===============================================================================
*/

-- =============================================================================
-- Create Report: datawarehouseanalytics.report_customers
-- =============================================================================

CREATE OR REPLACE VIEW datawarehouseanalytics.report_customers AS

WITH base_query AS (

    /*---------------------------------------------------------------------------
    1) Base Query: Retrieves core columns from tables
    ---------------------------------------------------------------------------*/

    SELECT
        f.order_number,
        f.product_key,
        f.order_date,
        f.sales_amount,
        f.quantity,

        c.customer_key,
        c.customer_number,

        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,

        YEAR(CURDATE()) - YEAR(c.birthdate) AS age

    FROM datawarehouseanalytics.fact_sales f

    LEFT JOIN datawarehouseanalytics.dim_customers c
        ON c.customer_key = f.customer_key

    WHERE f.order_date IS NOT NULL
        AND YEAR(f.order_date) > 0
        AND MONTH(f.order_date) > 0
),

customer_aggregation AS (

    /*---------------------------------------------------------------------------
    2) Customer Aggregations: Summarizes key metrics at customer level
    ---------------------------------------------------------------------------*/

    SELECT
        customer_key,
        customer_number,
        customer_name,
        age,

        COUNT(DISTINCT order_number) AS total_orders,

        SUM(sales_amount) AS total_sales,

        SUM(quantity) AS total_quantity,

        COUNT(DISTINCT product_key) AS total_products,

        MAX(order_date) AS last_order_date,

        PERIOD_DIFF(
            EXTRACT(YEAR_MONTH FROM MAX(order_date)),
            EXTRACT(YEAR_MONTH FROM MIN(order_date))
        ) AS lifespan

    FROM base_query

    GROUP BY
        customer_key,
        customer_number,
        customer_name,
        age
)

SELECT
    customer_key,
    customer_number,
    customer_name,
    age,

    -- Age Groups
    CASE
        WHEN age < 20 THEN 'Under 20'
        WHEN age BETWEEN 20 AND 29 THEN '20-29'
        WHEN age BETWEEN 30 AND 39 THEN '30-39'
        WHEN age BETWEEN 40 AND 49 THEN '40-49'
        ELSE '50 and above'
    END AS age_group,

    -- Customer Segments
    CASE
        WHEN lifespan >= 12 AND total_sales > 5000
            THEN 'VIP'

        WHEN lifespan >= 12 AND total_sales <= 5000
            THEN 'Regular'

        ELSE 'New'
    END AS customer_segment,

    last_order_date,

    -- Recency in Months
    PERIOD_DIFF(
        EXTRACT(YEAR_MONTH FROM CURDATE()),
        EXTRACT(YEAR_MONTH FROM last_order_date)
    ) AS recency,

    total_orders,
    total_sales,
    total_quantity,
    total_products,
    lifespan,

    -- Compute Average Order Value (AOV)
    CASE
        WHEN total_sales = 0 THEN 0
        ELSE total_sales / NULLIF(total_orders, 0)
    END AS avg_order_value,

    -- Compute Average Monthly Spend
    CASE
        WHEN lifespan = 0 THEN total_sales
        ELSE total_sales / lifespan
    END AS avg_monthly_spend

FROM customer_aggregation;