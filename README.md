# Farmers Market Analytics Warehouse (MySQL, CLI)

This project builds a small analytics warehouse on top of the **Farmers Market** database
(from the book SQL for Data Scientists) using **MySQL 8** and the  **Linux command line**.

## Tech stack
- MySQL 8 (Ubuntu)
- Pure SQL (no GUI)
- Linux CLI tools 
- Git & GitHub for version control

## Project Structure

- `sql/`
 - `01_staging_views_simple.sql` - staging views (stg_sales, stg_products, stg_vendors, stg_customers)
 - `02_dim_date.sql` - date dimension (dim_date) built from stg_sales date range
 - `03_dims_and_fact.sql` - dim_product, dim_vendor, dim_customer, fct_sales
 - `04_kpis.sql` - core KPI views (monthly revenue, vendor performance, AOV, etc.)
 - `05_advanced_kpis.sql` - advanced analytics views (top products, repeat rate, basket size, etc.)
- `data/`
 - sample CSV exports from the KPI views (e.g., monthly_revenue.csv, vendor_performance.csv)

**Note:** The raw `farmers_market` schema is not created by this project.
It comes from the _SQL for Data Scientist_book and is assumed to be loaded already.

## What This Warehouse Provides

- A clean **staging layer** on top of the raw Farmers Market tables
- Dimension tables:
 - `dim_date`
 - `dim_product`
 - `dim_vendor`
 - `dim_customer`
- Fact table:
 - `fct_sales` (with net revenue, quantities, payment info where available)

## KPI Views

Some of the key views:

- `vw_monthly_revenue` - revenue and orders per year_month
- `vw_vendor_performance` - revenue, orders, and units per vendor 
- `vw_category_pareto` - category contribution and cumulative share
- `vw_aov` - average order value and average items per order 
- `vw_payment_mix` - revenue share by payment method
- `vw_vendor_monthly_revenue`
- `vw_category_monthly_revenue`
- `vw_top_products_all_time`
- `vw_top_products_all_month`
- `vw_revenue_by_weekday_hour`
- `vw_repeat_customer_rate`
- `vw_category_basket_size`

## How to Use

1. Ensure you have a MySQL 8 server and the `farmers_market` database loaded.
2. Create an analytics user and config file (`~/.my_analytics.cnf`) with appropriate permissions.
3. Run the SQL scripts in order:

   ```bash
   mysql --defaults-extra-file=~/.my_analytics.cnf -e "SOURCE sql/01_staging_views_simple.sql"
   mysql --defaults-extra-file=~/.my_analytics.cnf -e "SOURCE sql/02_dim_date.sql"
   mysql --defaults-extra-file=~/.my_analytics.cnf -e "SOURCE sql/03_dims_and_fact.sql"
   mysql --defaults-extra-file=~/.my_analytics.cnf -e "SOURCE sql/04_kpis.sql"
   mysql --defaults-extra-file=~/.my_analytics.cnf -e "SOURCE sql/05_advanced_kpis.sql"

## Query views like:
mysql --defaults-extra-file=~/.my_analytics.cnf -D fm_analytics \ -e "SELECT * FROM vw_monthly_revenue ORDER BY year_month;"
