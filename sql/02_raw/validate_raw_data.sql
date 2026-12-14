CREATE DATABASE retail_dwh;

USE retail_dwh;
CREATE SCHEMA raw;


--total coun of rows in each table
SELECT 'customers' AS table_name, COUNT(*) AS total_rows
FROM raw.olist_customers_dataset

UNION ALL

SELECT 'geolocation', COUNT(*)
FROM raw.olist_geolocation_dataset

UNION ALL

SELECT 'order_items', COUNT(*)
FROM raw.olist_order_items_dataset

UNION ALL

SELECT 'order_payments', COUNT(*)
FROM raw.olist_order_payments_dataset

UNION ALL

SELECT 'order_reviews', COUNT(*)
FROM raw.olist_order_reviews_dataset

UNION ALl
SELECT 'orders', COUNT(*)
FROM raw.olist_orders_dataset

UNION ALL

SELECT 'products', COUNT(*)
FROM raw.olist_products_dataset

UNION ALL
SELECT 'sellers', COUNT(*)
FROM raw.olist_sellers_dataset

UNION ALL

SELECT 'category_translation', COUNT(*)
FROM raw.product_category_name_translation;



