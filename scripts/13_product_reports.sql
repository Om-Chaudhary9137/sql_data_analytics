/*
===============================================================================
Purpose:
    - This report consolidates key product metrics and behaviors.

Highlights:
    1. Gathers essential fields such as product name, category, subcategory, and cost.
    2. Segments products by revenue to identify High-Performers, Mid-Range, or Low-Performers.
    3. Aggregates product-level metrics:
       - total orders
       - total sales
       - total quantity sold
       - total customers (unique)
       - lifespan (in months)
    4. Calculates valuable KPIs:
       - recency (months since last sale)
       - average order revenue (AOR)
       - average monthly revenue
===============================================================================
*/
-- =============================================================================
-- Create Report: datawarehouseanalytics.report_products
-- =============================================================================

CREATE OR REPLACE VIEW datawarehouseanalytics.report_products AS

WITH base_query AS (

    /*---------------------------------------------------------------------------
    1) Base Query: Retrieves core columns from fact_sales and dim_products
    ---------------------------------------------------------------------------*/

    SELECT
        f.order_number,
        f.order_date,
        f.customer_key,
        f.sales_amount,
        f.quantity,

        p.product_key,
        p.product_name,
        p.category,
        p.subcategory,
        p.cost

    FROM datawarehouseanalytics.fact_sales f

    LEFT JOIN datawarehouseanalytics.dim_products p
        ON f.product_key = p.product_key

    WHERE f.order_date IS NOT NULL
        AND YEAR(f.order_date) > 0
        AND MONTH(f.order_date) > 0
),

product_aggregations AS (

    /*---------------------------------------------------------------------------
    2) Product Aggregations: Summarizes key metrics at product level
    ---------------------------------------------------------------------------*/

    SELECT
        product_key,
        product_name,
        category,
        subcategory,
        cost,

        -- Product Lifespan in Months
        PERIOD_DIFF(
            EXTRACT(YEAR_MONTH FROM MAX(order_date)),
            EXTRACT(YEAR_MONTH FROM MIN(order_date))
        ) AS lifespan,

        MAX(order_date) AS last_sale_date,

        COUNT(DISTINCT order_number) AS total_orders,

        COUNT(DISTINCT customer_key) AS total_customers,

        SUM(sales_amount) AS total_sales,

        SUM(quantity) AS total_quantity,

        -- Average Selling Price
        ROUND(
            AVG(
                CAST(sales_amount AS DECIMAL(20,2))
                / NULLIF(quantity, 0)
            ),
            1
        ) AS avg_selling_price

    FROM base_query

    GROUP BY
        product_key,
        product_name,
        category,
        subcategory,
        cost
)

/*---------------------------------------------------------------------------
3) Final Query: Combines all product results into one output
---------------------------------------------------------------------------*/

SELECT
    product_key,
    product_name,
    category,
    subcategory,
    cost,

    last_sale_date,

    -- Recency in Months
    PERIOD_DIFF(
        EXTRACT(YEAR_MONTH FROM CURDATE()),
        EXTRACT(YEAR_MONTH FROM last_sale_date)
    ) AS recency_in_months,

    -- Product Segmentation
    CASE
        WHEN total_sales > 50000
            THEN 'High-Performer'

        WHEN total_sales >= 10000
            THEN 'Mid-Range'

        ELSE 'Low-Performer'
    END AS product_segment,

    lifespan,
    total_orders,
    total_sales,
    total_quantity,
    total_customers,
    avg_selling_price,

    -- Average Order Revenue (AOR)
    CASE
        WHEN total_orders = 0 THEN 0
        ELSE total_sales / total_orders
    END AS avg_order_revenue,

    -- Average Monthly Revenue
    CASE
        WHEN lifespan = 0 THEN total_sales
        ELSE total_sales / lifespan
    END AS avg_monthly_revenue

FROM product_aggregations;