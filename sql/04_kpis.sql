USE fm_analytics;

-- 1) Monthly revenue + order counts
CREATE OR REPLACE VIEW vw_monthly_revenue AS
SELECT
  fs.year_month,
  ROUND(SUM(fs.net_revenue_incl_tax),2) AS total_revenue,
  COUNT(DISTINCT fs.sale_id)            AS orders
FROM fct_sales fs
GROUP BY fs.year_month
ORDER BY fs.year_month;

-- 2) Vendor performance (revenue, orders, units)
CREATE OR REPLACE VIEW vw_vendor_performance AS
SELECT
  v.vendor_id,
  v.vendor_name,
  ROUND(SUM(fs.net_revenue_incl_tax),2) AS revenue,
  COUNT(DISTINCT fs.sale_id)            AS orders,
  SUM(fs.quantity)                      AS units
FROM fct_sales fs
JOIN dim_vendor v ON v.vendor_id = fs.vendor_id
GROUP BY v.vendor_id, v.vendor_name
ORDER BY revenue DESC;

-- 3) Category Pareto (80/20)
CREATE OR REPLACE VIEW vw_category_pareto AS
WITH cat_rev AS (
  SELECT dp.category, ROUND(SUM(fs.net_revenue_incl_tax),2) AS revenue
  FROM fct_sales fs
  JOIN dim_product dp ON dp.product_id = fs.product_id
  GROUP BY dp.category
),
ranked AS (
  SELECT
    category,
    revenue,
    RANK() OVER (ORDER BY revenue DESC) AS rnk,
    SUM(revenue) OVER ()                AS total_rev,
    SUM(revenue) OVER (ORDER BY revenue DESC) AS cum_rev
  FROM cat_rev
)
SELECT
  category,
  revenue,
  ROUND(100.0 * revenue / total_rev,2) AS share_pct,
  ROUND(100.0 * cum_rev / total_rev,2) AS cum_share_pct
FROM ranked
ORDER BY revenue DESC;

-- 4) AOV & average items per order
CREATE OR REPLACE VIEW vw_aov AS
SELECT
  fs.year_month,
  ROUND(SUM(fs.net_revenue_incl_tax) / NULLIF(COUNT(DISTINCT fs.sale_id),0),2) AS aov,
  ROUND(SUM(fs.quantity) / NULLIF(COUNT(DISTINCT fs.sale_id),0),2)             AS avg_items_per_order
FROM fct_sales fs
GROUP BY fs.year_month
ORDER BY fs.year_month;

-- 5) Daily revenue (handy for quick checks/dashboards)
CREATE OR REPLACE VIEW vw_daily_revenue AS
SELECT
  fs.sale_date,
  ROUND(SUM(fs.net_revenue_incl_tax),2) AS total_revenue,
  COUNT(DISTINCT fs.sale_id)            AS orders
FROM fct_sales fs
GROUP BY fs.sale_date
ORDER BY fs.sale_date;

-- 6) Payment method mix (your data may be 'unknown')
CREATE OR REPLACE VIEW vw_payment_mix AS
SELECT
  payment_method,
  ROUND(SUM(net_revenue_incl_tax),2) AS revenue,
  ROUND(100.0 * SUM(net_revenue_incl_tax) / NULLIF(SUM(SUM(net_revenue_incl_tax)) OVER (),0),2) AS revenue_share_pct
FROM fct_sales
GROUP BY payment_method
ORDER BY revenue DESC;


