# Sales Data Warehouse & Advanced SQL Analytics (MySQL)

![SQL](https://img.shields.io/badge/SQL-MySQL%208.0%2B-4479A1?logo=mysql&logoColor=white)
![Focus](https://img.shields.io/badge/Focus-Business%20Analytics-267D76)
![Scripts](https://img.shields.io/badge/SQL%20Scripts-14-425A70)

A portfolio-oriented SQL analytics project that turns transactional sales data into business insights. The repository covers a **14-script learning and reporting workflow**, from database initialization and exploration to time-series analysis, ranking, customer segmentation, and product performance reporting.

The scripts use **MySQL**, a sales fact table, customer and product dimension tables, **common table expressions (CTEs)**, **window functions**, and reusable reporting views.

> **Project status:** The scripts have been reviewed for code quality. Several documented validation and SQL corrections remain before the repository should be described as fully tested or production-ready. See [Data quality and known issues](#data-quality-and-known-issues).

## Contents

- [Project objectives](#project-objectives)
- [Technology and skills](#technology-and-skills)
- [Data model](#data-model)
- [All 14 SQL scripts](#all-14-sql-scripts)
- [Key analytics and business rules](#key-analytics-and-business-rules)
- [Getting started](#getting-started)
- [Data quality and known issues](#data-quality-and-known-issues)
- [Next steps](#next-steps)

## Project objectives

The analyses explore questions such as:

1. What are total sales, units sold, order volume, and customer counts?
2. How do sales change by month and year?
3. Which products and customers generate the most revenue?
4. How does each product category contribute to overall sales?
5. How does a product's current-year revenue compare with its historical average and previous available year?
6. How can customers be categorized by purchasing history and spending?
7. Which products are high, mid-range, or low revenue performers?
8. How recently have customers purchased or products sold?

## Technology and skills

| Area | Methods |
| --- | --- |
| Database | MySQL 8.0+, relational tables, CSV imports |
| Exploration | `INFORMATION_SCHEMA`, `DISTINCT`, `MIN`, `MAX` |
| Aggregations | `SUM`, `AVG`, `COUNT(DISTINCT ...)`, `GROUP BY` |
| Joins | `LEFT JOIN` across fact and dimension tables |
| Advanced SQL | CTEs, subqueries, `CASE`, window functions |
| Time series | `YEAR`, `MONTH`, `DATE_FORMAT`, `TIMESTAMPDIFF`, `PERIOD_DIFF` |
| Ranking | `RANK`, `LAG`, `ORDER BY`, `LIMIT` |
| Reporting | `CREATE OR REPLACE VIEW` |

## Data model

The SQL files reference the `datawarehouseanalytics` database and three core tables:

| Table | Grain / purpose | Key fields |
| --- | --- | --- |
| `fact_sales` | Sales transaction line items | `order_number`, `order_date`, `product_key`, `customer_key`, `sales_amount`, `quantity`, `price` |
| `dim_customers` | Customer attributes | `customer_key`, `customer_number`, names, country, gender, birthdate |
| `dim_products` | Product attributes | `product_key`, `product_name`, category, subcategory, maintenance, cost |

**Logical joins**

- `fact_sales.customer_key = dim_customers.customer_key`
- `fact_sales.product_key = dim_products.product_key`

Because a sales order can have more than one line item, the reporting logic uses `COUNT(DISTINCT order_number)` for order counts.

> The initialization script defines the tables but does **not** currently declare primary or foreign key constraints. These are logical relationships used by queries, not enforced constraints.

## All 14 SQL scripts

The script names below match the reviewed SQL files. The intended workflow is numerical, starting at `00` and ending at `13`.

| # | Script | Purpose | Main SQL concepts |
| --- | --- | --- | --- |
| 00 | `00_init_database.sql` | Create database/tables and load source CSVs | DDL, `LOAD DATA LOCAL INFILE`, `TRUNCATE` |
| 01 | `01_database_exploration.sql` | Inspect tables, columns, types and nullability | `INFORMATION_SCHEMA` |
| 02 | `02_dimensions_exploration.sql` | Explore countries, categories, subcategories and products | `DISTINCT`, `ORDER BY` |
| 03 | `03_date_range_exploration.sql` | Examine order-date range and customer age extremes | `MIN`, `MAX`, `TIMESTAMPDIFF` |
| 04 | `04_measures_explorations.sql` | Calculate overall business KPIs | `SUM`, `AVG`, `COUNT`, `UNION ALL` |
| 05 | `05_magnitude_analysis.sql` | Break down counts, sales and quantities by dimension | `GROUP BY`, joins, aggregates |
| 06 | `06_ranking_analysis.sql` | Identify leading and trailing products and customers | `RANK()`, `LIMIT`, sorting |
| 07 | `07_change_over_time_analysis.sql` | Analyze month- and year-level sales trends | Date extraction and formatting |
| 08 | `08_cumulative_analysis.sql` | Calculate cumulative revenue and cumulative average price | `SUM() OVER`, `AVG() OVER` |
| 09 | `09_performance_analysis.sql` | Compare product sales to averages and prior available periods | `LAG()`, `AVG() OVER`, `CASE` |
| 10 | `10_data_segmentation.sql` | Segment customers using spending and lifespan | CTEs, `CASE`, `PERIOD_DIFF` |
| 11 | `11_part_to_whole_analysis.sql` | Measure category contribution to overall revenue | CTEs, `SUM() OVER()` |
| 12 | `12_customers_reports.sql` | Define a comprehensive customer reporting view | CTEs, segmentation, KPIs, views |
| 13 | `13_product_reports.sql` | Define a comprehensive product reporting view | CTEs, segmentation, KPIs, views |

### Analysis workflow

**Preparation (00)** → **Explore data (01–04)** → **Business analysis (05–11)** → **Reusable reporting views (12–13)**

## Key analytics and business rules

### Core business measures

- **Total sales:** `SUM(sales_amount)`
- **Total quantity sold:** `SUM(quantity)`
- **Total orders:** `COUNT(DISTINCT order_number)`
- **Unique purchasing customers:** `COUNT(DISTINCT customer_key)` from sales transactions
- **Category share of sales:** `(category_sales / overall_sales) * 100`

> `COUNT(quantity)` counts non-null rows and must not be confused with units sold. Similarly, `COUNT(customer_key)` on the fact table counts non-null transaction-line keys, not unique customers.

### Examples of SQL analyses

**Monthly revenue**

```sql
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
    SUM(sales_amount) AS total_sales
FROM datawarehouseanalytics.fact_sales
WHERE order_date IS NOT NULL
  AND YEAR(order_date) > 0
  AND MONTH(order_date) > 0
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY sales_month;
```

**Category revenue contribution**

```sql
WITH category_sales AS (
    SELECT p.category, SUM(f.sales_amount) AS total_sales
    FROM datawarehouseanalytics.fact_sales AS f
    LEFT JOIN datawarehouseanalytics.dim_products AS p
      ON f.product_key = p.product_key
    GROUP BY p.category
)
SELECT
    category,
    total_sales,
    SUM(total_sales) OVER () AS overall_sales,
    ROUND(100.0 * total_sales /
          NULLIF(SUM(total_sales) OVER (), 0), 2) AS percentage_of_total
FROM category_sales
ORDER BY total_sales DESC;
```

### Customer segmentation

`12_customers_reports.sql` creates `datawarehouseanalytics.report_customers` and includes customer names, age groups, transaction measures, recency, lifespan, and spend KPIs.

| Segment | Current rule |
| --- | --- |
| VIP | Lifespan ≥ 12 months **and** total sales > 5,000 |
| Regular | Lifespan ≥ 12 months **and** total sales ≤ 5,000 |
| New | Otherwise |

Age bands: **Under 20**, **20–29**, **30–39**, **40–49**, **50 and above**.

Customer KPIs include:

- Average order value = total sales / distinct orders
- Average monthly spend = total sales / lifespan (with a special rule when lifespan is zero)
- Recency = month-based difference from last order to the current date

### Product performance segmentation

`13_product_reports.sql` creates `datawarehouseanalytics.report_products` including product metadata, sales, orders, unique customers, product lifespan, recency, average selling price and revenue KPIs.

| Segment | Current rule |
| --- | --- |
| High-Performer | Total sales > 50,000 |
| Mid-Range | Total sales ≥ 10,000 and ≤ 50,000 |
| Low-Performer | Total sales < 10,000 |

These values are **project-defined analytical thresholds**, not external business benchmarks.

The script's `avg_selling_price` currently averages per-row unit prices (`AVG(sales_amount / quantity)` for nonzero quantities). For a **quantity-weighted** realized unit price, use `SUM(sales_amount) / SUM(quantity)` instead; these measure different things.

## Getting started

### Requirements

- MySQL **8.0+**
- A MySQL-compatible query editor/client
- Source CSVs for customers, products and sales
- Permission to create a database, load local files, and create views

### Suggested execution sequence

1. **Back up any existing data.** `00_init_database.sql` contains `DROP DATABASE IF EXISTS` and `TRUNCATE TABLE` statements: running it against an existing populated database is destructive.
2. Review and update the Windows-specific paths in `LOAD DATA LOCAL INFILE` commands, and confirm client/server local-file settings.
3. Confirm source CSV field order, data types, and import mappings before loading.
4. Run `00_init_database.sql` **only in a safe, intended environment**.
5. Inspect database schema and data with scripts **01–04**.
6. Explore metrics and trends with scripts **05–11**.
7. Review and run scripts **12–13** to create the reporting views.
8. Execute validation checks and compare key measures with source files.

Example verification SQL:

```sql
-- Basic row counts
SELECT COUNT(*) AS sales_rows
FROM datawarehouseanalytics.fact_sales;

SELECT COUNT(*) AS product_rows
FROM datawarehouseanalytics.dim_products;

SELECT COUNT(*) AS customer_rows
FROM datawarehouseanalytics.dim_customers;

-- Invalid order dates
SELECT
    COUNT(*) AS invalid_order_dates
FROM datawarehouseanalytics.fact_sales
WHERE order_date IS NULL
   OR YEAR(order_date) = 0
   OR MONTH(order_date) = 0;

-- View checks (after both views have been created)
SELECT * FROM datawarehouseanalytics.report_customers LIMIT 10;
SELECT * FROM datawarehouseanalytics.report_products LIMIT 10;
```

### Suggested repository layout

If the SQL scripts are stored under a `scripts/` directory, a clean layout is:

```text
sales-data-warehouse-mysql/
├── README.md
├── scripts/
│   ├── 00_init_database.sql
│   ├── 01_database_exploration.sql
│   ├── 02_dimensions_exploration.sql
│   ├── 03_date_range_exploration.sql
│   ├── 04_measures_explorations.sql
│   ├── 05_magnitude_analysis.sql
│   ├── 06_ranking_analysis.sql
│   ├── 07_change_over_time_analysis.sql
│   ├── 08_cumulative_analysis.sql
│   ├── 09_performance_analysis.sql
│   ├── 10_data_segmentation.sql
│   ├── 11_part_to_whole_analysis.sql
│   ├── 12_customers_reports.sql
│   └── 13_product_reports.sql
├── datasets/              # Add only when redistribution is permitted
└── screenshots/           # Optional evidence of executed queries
```

This illustrates a **recommended organization**. Move files or adjust the tree to match your actual repository before publishing.

## Data quality and known issues

These were found during analysis of the provided scripts and prior comparison of local query outputs; they have **not** all been resolved or independently re-tested.

| Area | Finding | Recommended action |
| --- | --- | --- |
| Source import | Previous fact-table inspection showed **19 rows** with `order_date = '0000-00-00'` and **4,992 total sales** | Reconcile original CSV values and import mapping; date-dependent queries currently exclude those rows |
| Product import | A prior comparison showed `cost` values of zero in MySQL for products with nonzero source costs | Verify cost mapping and reload/repair values against source data |
| Initialization (00) | Drops the entire database and truncates tables | Back up data; isolate destructive setup steps |
| Database exploration (01) | Missing semicolon between consecutive column-metadata queries | Fix statement separator before running full file |
| Measures (04) | `COUNT(customer_key)` on sales rows is labeled like a unique customer count | Use `COUNT(DISTINCT customer_key)` for customers who purchased |
| Ranking (06) | `RANK() <= 5` may return >5 records on ties | Decide whether ties are desired; use `ROW_NUMBER()` for exactly five |
| Date labels (07) | Sorting `%Y-%b` strings sorts abbreviated month names alphabetically | Order by numeric year and month |
| Cumulative analysis (08) | The query uses `'%y-01-01'` while the comment describes monthly sales | Decide annual vs monthly, use `%Y` and correct the grouping period |
| Performance (09) | First available year has no prior period; `LAG` produces NULL | Use explicit `No Previous Year` handling |
| Segmentation (10) | Comment describes product cost ranges but code segments customers | Align comment with implemented query |
| Customer report (12) | Approximate age calculation and NULL birthdate bucketing | Use completed age if desired; add `Unknown` age group |
| KPI definition (12–13) | `PERIOD_DIFF` counts month boundaries; zero-lifespan handling is a business assumption | Clearly document the metric interpretation |

**Validation matters:** Excluding invalid-date rows may cause date-based analyses to differ from all-time sales totals. Do not interpret this as a discrepancy until the source data is reconciled.

## Next steps

- [ ] Fix syntax and date-formatting issues identified above.
- [ ] Validate source CSV mapping, null values, and zero dates.
- [ ] Add primary/foreign key constraints if data quality permits.
- [ ] Reconcile sales, quantity, and customer measures across reports.
- [ ] Document dataset provenance and redistribution rights.
- [ ] Save reproducible query results and optional report screenshots.
- [ ] Optionally connect reusable MySQL views to Power BI for dashboarding.

## Dataset attribution & licensing

Before distributing any CSV datasets, add the original source link and confirm its license. Add a separate `LICENSE` file if you want to grant others permission to reuse your own SQL code.
