USE fm_analytics;

CREATE OR REPLACE VIEW stg_sales AS
SELECT
  
  ROW_NUMBER() OVER ()  AS sale_id,
  COALESCE(cp.transaction_time, cp.market_date) AS sale_datetime,
  cp.product_id,
  cp.vendor_id,
  cp.customer_id,
  NULL AS market_id,
  cp.quantity,
  cp.cost_to_customer_per_qty AS unit_price,
  NULL AS discount_amount,
  NULL AS tax_amount,
  NULL AS payment_method
FROM farmers_market.customer_purchases cp;

CREATE OR REPLACE VIEW stg_products AS
SELECT
  p.product_id,
  p.product_name AS product_name,
  pc.product_category_name AS category,
  p.product_size AS product_size,
  p.product_qty_type AS quantity_type
FROM farmers_market.product p
LEFT JOIN farmers_market.product_category pc
  ON pc.product_category_id = p.product_category_id;

CREATE OR REPLACE VIEW stg_vendors AS
SELECT 
  v.vendor_id,
  v.vendor_name AS vendor_name,
  NULL AS city,
  NULL AS region,
  v.vendor_type,
  v.vendor_owner_first_name,
  v.vendor_owner_last_name
FROM farmers_market.vendor v;

CREATE OR REPLACE VIEW stg_customers AS 
SELECT 
  c.customer_id,
  c.customer_first_name AS first_name,
  c.customer_last_name AS last_name,
  NULL AS city,
  NULL AS region
FROM farmers_market.customer c;

CREATE OR REPLACE VIEW stg_markets AS 
SELECT
  NULL AS market_id,
  NULL AS market_name,
  NULL AS city,
  NULL AS region,
  NULL AS weekday
FROM DUAL LIMIT 0;
