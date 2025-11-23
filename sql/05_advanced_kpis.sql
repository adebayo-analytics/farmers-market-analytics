USE fm_analytics;

-- 1) Vendor revenue by month
CREATE OR REPLACE VIEW vw_vendor_monthly_revenue AS
SELECT
  fs.year_month,
  v.vendor_id,
  v.vendor_name,
  ROUND(SUM(fs.net_revenue_incl_tax),2) AS revenue,
  COUNT(DISTINCT fs.sale_id)            AS orders,
  SUM(fs.quantity)                      AS units
FROM fct_sales fs
JOIN dim_vendor v ON v.vendor_id = fs.vendor_id
GROUP BY fs.year_month, v.vendor_id, v.vendor_name;

-- 2) Category revenue by month
CREATE OR REPLACE VIEW vw_top_products_all_time AS 
SELECT
  dp.product_id,
  dp.product_name,
  dp.category,
  ROUND(SUM(fs.net_revenue_incl_tax),2) AS revenue,
  COUNT(DISTINCT fs.sale_id)            AS orders,
  SUM(fs.quantity)                      AS units
FROM fct_sales fs
JOIN dim_product dp ON dp.product_id = fs.product_id
GROUP BY fs.year_month, dp.category;
 
-- 3) Top products (all-time)
CREATE OR REPLACE VIEW vw_top_products_all_time AS 
SELECT 
  dp.product_id,
  dp.product_name,
  dp.category,
  ROUND(SUM(fs.net_revenue_incl_tax),2) AS revenue,
  SUM(fs.quantity)                      AS units,
  COUNT(DISTINCT fs.sale_id)            AS orders,
  RANK() OVER (ORDER BY SUM(fs.net_revenue_incl_tax) DESC) AS revenue_rank
FROM fct_sales fs
JOIN dim_product dp ON dp.product_id = fs.product_id
GROUP BY dp.product_id, dp.product_name, dp.category;


-- 4) Top products by month (ranked)
CREATE OR REPLACE VIEW vw_top_products_by_month AS
SELECT *
FROM (
  SELECT
    mp.year_month,
    mp.product_id,
    mp.product_name,
    mp.category,
    mp.revenue,
    mp.units,
    mp.orders,
    ROW_NUMBER() OVER (
      PARTITION BY mp.year_month
      ORDER BY mp.revenue DESC
    ) AS month_rank
   FROM (
   SELECT
     fs.year_month,
     dp.product_id,
     dp.product_name,
     dp.category,
     ROUND(SUM(fs.net_revenue_incl_tax),2) AS revenue,
     SUM(fs.quantity)                      AS units,
     COUNT(DISTINCT fs.sale_id)            AS orders
  FROM fct_sales fs
  JOIN dim_product dp ON dp.product_id = fs.product_id
  GROUP BY fs.year_month, dp.product_id, dp.product_name, dp.category
 ) AS mp
) AS ranked
WHERE month_rank <= 10;


-- 5) Revenue heatmap: Day-of-week * Hour
--  (join on sale_id to get the hour from stg_sales)
CREATE OR REPLACE VIEW vw_revenue_by_weekday_hour AS
SELECT
  DAYOFWEEK(s.sale_datetime) AS dow,   -- 1=Sun ... 7=Sat
  HOUR(s.sale_datetime)      AS hour24, -- 0..23
  ROUND(SUM(f.net_revenue_incl_tax),2)  AS revenue,
  COUNT(DISTINCT f.sale_id)             AS orders
FROM fct_sales f
JOIN stg_sales s USING (sale_id)
GROUP BY DAYOFWEEK(s.sale_datetime), HOUR(s.sale_datetime);

-- 6) First purchase date per customer
CREATE OR REPLACE VIEW vw_customer_first_purchase AS
SELECT
  fs.customer_id,
  MIN(fs.sale_date) AS first_purchase_date
FROM fct_sales fs
GROUP BY fs.customer_id;

-- 7) Repeat customer rate by month
-- new_customers: first purchase falls in this month
-- repeat_customers: purchased this month AND first purchase < this month start
CREATE OR REPLACE VIEW vw_repeat_customer_rate AS
WITH month_orders AS (
  SELECT
    fs.year_month,
    fs.customer_id
  FROM fct_sales fs
  GROUP BY fs.year_month, fs.customer_id
),
firsts AS (
  SELECT
    c.customer_id,
    DATE_FORMAT(fp.first_purchase_date, '%Y-%m') AS first_year_month
  FROM vw_customer_first_purchase fp
  JOIN dim_customer c ON c.customer_id = fp.customer_id
)
SELECT
  m.year_month,
  COUNT(*)                                    AS customers_this_month,
  SUM(firsts.first_year_month = m.year_month) AS new_customers,
  SUM(firsts.first_year_month < m.year_month) AS repear_customers,
  ROUND(100.0 * SUM(firsts.first_year_month < m.year_month) / NULLIF(COUNT(*),0), 2) AS repeat_rate_pct
FROM month_orders m
JOIN firsts ON firsts.customer_id = m.customer_id
GROUP BY m.year_month;

-- 8) Basket size by category per month (avg qty per order)
CREATE OR REPLACE VIEW vw_category_basket_size AS
SELECT
  oi.year_month,
  oi.category,
  ROUND(AVG(oi.items_in_order_cat), 2) AS avg_items_per_order_in_category
FROM (
  SELECT
    fs.sale_id,
    fs.year_month,
    dp.category,
    SUM(fs.quantity) AS items_in_order_cat
  FROM fct_sales fs
  JOIN dim_product dp
    ON dp.product_id = fs.product_id
  GROUP BY fs.sale_id, fs.year_month, dp.category
) AS oi
GROUP BY oi.year_month, oi.category;




