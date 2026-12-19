/*
===============================================================================
Data Segmentation Analysis
===============================================================================
Purpose:
    - To group data into meaningful categories for targeted insights.
    - For customer segmentation, product categorization, or regional analysis.

SQL Functions Used:
    - CASE: Defines custom segmentation logic.
    - GROUP BY: Groups data into segments.
===============================================================================
*/

/*Segment products into cost ranges and 
count how many products fall into each segment*/

WITH customer_spending AS (
    SELECT
        c.customer_key,
        SUM(f.sales_amount) AS total_spending,
        MIN(f.order_date) AS first_order,
        MAX(f.order_date) AS last_order,

        PERIOD_DIFF(
            EXTRACT(YEAR_MONTH FROM MAX(f.order_date)),
            EXTRACT(YEAR_MONTH FROM MIN(f.order_date))
        ) AS lifespan

    FROM datawarehouseanalytics.fact_sales f

    LEFT JOIN datawarehouseanalytics.dim_customers c
        ON f.customer_key = c.customer_key

    WHERE f.order_date IS NOT NULL
        AND YEAR(f.order_date) > 0
        AND MONTH(f.order_date) > 0

    GROUP BY c.customer_key
)

SELECT
    customer_segment,
    COUNT(customer_key) AS total_customers

FROM (
    SELECT
        customer_key,

        CASE
            WHEN lifespan >= 12
                 AND total_spending > 5000
            THEN 'VIP'

            WHEN lifespan >= 12
                 AND total_spending <= 5000
            THEN 'Regular'

            ELSE 'New'
        END AS customer_segment

    FROM customer_spending
) AS segmented_customers

GROUP BY customer_segment
ORDER BY total_customers DESC;

