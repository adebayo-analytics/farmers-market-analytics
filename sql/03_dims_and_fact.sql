USE fm_analytics;

-- Product dimension (matches the stg_products: product_size, quantity_type)
CREATE OR REPLACE VIEW dim_product AS
SELECT
  p.product_id,
  p.product_name,
  p.category,
  p.product_size,
  p.quantity_type
FROM stg_products p;

-- Vendor dimension (city/region are NULL in your staging; that's OK)
CREATE OR REPLACE VIEW dim_vendor AS
SELECT
  v.vendor_id,
  v.vendor_name,
  v.city    AS vendor_city,
  v.region  AS vendor_region,
  v.vendor_type,
  v.vendor_owner_first_name,
  v.vendor_owner_last_name
FROM stg_vendors v;

-- Customer dimension (uses the aliases you set in stg_customers)
CREATE OR REPLACE VIEW dim_customer AS
SELECT
  c.customer_id,
  c.first_name,
  c.last_name,
  c.city    AS customer_city,
  c.region  AS customer_region
FROM stg_customers c;

-- Sales fact view: join date attributes + revenue math
CREATE OR REPLACE VIEW fct_sales AS
SELECT
  s.sale_id,
  DATE(s.sale_datetime)                AS sale_date,
  dd.year_month,
  s.product_id,
  s.vendor_id,
  s.customer_id,
  s.market_id,
  s.quantity,
  s.unit_price,
  COALESCE(s.discount_amount,0)     AS discount_amount,
  COALESCE(s.tax_amount,0)          AS tax_amount,
  COALESCE(s.payment_method,'unkown') AS payment_method,
  (s.quantity * s.unit_price) - COALESCE(s.discount_amount,0)                                AS net_revenue_excl_tax,
  (s.quantity * s.unit_price) - COALESCE(s.discount_amount,0) + COALESCE(s.tax_amount,0)    AS net_revenue_incl_tax
FROM stg_sales s
JOIN dim_date dd ON dd.date_key = DATE(s.sale_datetime);
