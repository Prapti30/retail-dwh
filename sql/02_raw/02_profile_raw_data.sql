/*
PROJECT: Retail Data Warehouse
DATASET: Brazilian E-Commerce (Olist)
PHASE: Raw Data Profiling

OBJECTIVE:
1. Check total records.
2. Identify missing values.
3. Identify duplicate records.
4. Identify orphan records.
5. Explore business data.
*/

USE retail_dwh;
-- ==========================================
-- 2.1 ROW COUNT ANALYSIS
-- ==========================================

-- 1. Customers
SELECT COUNT(*) AS total_customers
FROM raw.olist_customers_dataset;

-- 2. Geolocation
SELECT COUNT(*) AS total_geolocation_records
FROM raw.olist_geolocation_dataset;

-- 3. Order Items
SELECT COUNT(*) AS total_order_items
FROM raw.olist_order_items_dataset;

-- 4. Order Payments
SELECT COUNT(*) AS total_payments
FROM raw.olist_order_payments_dataset;

-- 5. Order Reviews
SELECT COUNT(*) AS total_reviews
FROM raw.olist_order_reviews_dataset;

-- 6. Orders
SELECT COUNT(*) AS total_orders
FROM raw.olist_orders_dataset;

-- 7. Products
SELECT COUNT(*) AS total_products
FROM raw.olist_products_dataset;

-- 8. Sellers
SELECT COUNT(*) AS total_sellers
FROM raw.olist_sellers_dataset;

-- 9. Category Translation
SELECT COUNT(*) AS total_categories
FROM raw.product_category_name_translation;

-- Check missing customer information

SELECT
    COUNT(*) AS total_rows,

    SUM(CASE WHEN customer_id IS NULL
        THEN 1 ELSE 0 END) AS missing_customer_id,

    SUM(CASE WHEN customer_unique_id IS NULL
        THEN 1 ELSE 0 END) AS missing_unique_id,

    SUM(CASE WHEN customer_city IS NULL
        THEN 1 ELSE 0 END) AS missing_city,

    SUM(CASE WHEN customer_state IS NULL
        THEN 1 ELSE 0 END) AS missing_state

FROM raw.olist_customers_dataset;

-- Check missing order information

SELECT
    COUNT(*) AS total_orders,

    SUM(CASE WHEN order_id IS NULL
        THEN 1 ELSE 0 END) AS missing_order_id,

    SUM(CASE WHEN customer_id IS NULL
        THEN 1 ELSE 0 END) AS missing_customer_id,

    SUM(CASE WHEN order_status IS NULL
        THEN 1 ELSE 0 END) AS missing_status,

    SUM(CASE WHEN order_approved_at IS NULL
        THEN 1 ELSE 0 END) AS missing_approval_date,

    SUM(CASE WHEN order_delivered_carrier_date IS NULL
        THEN 1 ELSE 0 END) AS missing_carrier_date,

    SUM(CASE WHEN order_delivered_customer_date IS NULL
        THEN 1 ELSE 0 END) AS missing_delivery_date

FROM raw.olist_orders_dataset;


-- Check missing product information

SELECT
    COUNT(*) AS total_products,

    SUM(CASE WHEN product_id IS NULL
        THEN 1 ELSE 0 END) AS missing_product_id,

    SUM(CASE WHEN product_category_name IS NULL
        THEN 1 ELSE 0 END) AS missing_category,

    SUM(CASE WHEN product_weight_g IS NULL
        THEN 1 ELSE 0 END) AS missing_weight,

    SUM(CASE WHEN product_length_cm IS NULL
        THEN 1 ELSE 0 END) AS missing_length,

    SUM(CASE WHEN product_height_cm IS NULL
        THEN 1 ELSE 0 END) AS missing_height,

    SUM(CASE WHEN product_width_cm IS NULL
        THEN 1 ELSE 0 END) AS missing_width

FROM raw.olist_products_dataset;

SELECT
    COUNT(*) AS total_items,

    SUM(CASE WHEN order_id IS NULL
        THEN 1 ELSE 0 END) AS missing_order_id,

    SUM(CASE WHEN product_id IS NULL
        THEN 1 ELSE 0 END) AS missing_product_id,

    SUM(CASE WHEN seller_id IS NULL
        THEN 1 ELSE 0 END) AS missing_seller_id,

    SUM(CASE WHEN price IS NULL
        THEN 1 ELSE 0 END) AS missing_price,

    SUM(CASE WHEN freight_value IS NULL
        THEN 1 ELSE 0 END) AS missing_freight

FROM raw.olist_order_items_dataset;


SELECT
    COUNT(*) AS total_items,

    SUM(CASE WHEN order_id IS NULL
        THEN 1 ELSE 0 END) AS missing_order_id,

    SUM(CASE WHEN product_id IS NULL
        THEN 1 ELSE 0 END) AS missing_product_id,

    SUM(CASE WHEN seller_id IS NULL
        THEN 1 ELSE 0 END) AS missing_seller_id,

    SUM(CASE WHEN price IS NULL
        THEN 1 ELSE 0 END) AS missing_price,

    SUM(CASE WHEN freight_value IS NULL
        THEN 1 ELSE 0 END) AS missing_freight

FROM raw.olist_order_items_dataset;

SELECT
    COUNT(*) AS total_payments,

    SUM(CASE WHEN order_id IS NULL
        THEN 1 ELSE 0 END) AS missing_order_id,

    SUM(CASE WHEN payment_type IS NULL
        THEN 1 ELSE 0 END) AS missing_payment_type,

    SUM(CASE WHEN payment_value IS NULL
        THEN 1 ELSE 0 END) AS missing_payment_value

FROM raw.olist_order_payments_dataset;

SELECT
    COUNT(*) AS total_reviews,

    SUM(CASE WHEN review_id IS NULL
        THEN 1 ELSE 0 END) AS missing_review_id,

    SUM(CASE WHEN order_id IS NULL
        THEN 1 ELSE 0 END) AS missing_order_id,

    SUM(CASE WHEN review_score IS NULL
        THEN 1 ELSE 0 END) AS missing_review_score,

    SUM(CASE WHEN review_comment_message IS NULL
        THEN 1 ELSE 0 END) AS missing_comments

FROM raw.olist_order_reviews_dataset;

SELECT
    COUNT(*) AS total_sellers,

    SUM(CASE WHEN seller_id IS NULL
        THEN 1 ELSE 0 END) AS missing_seller_id,

    SUM(CASE WHEN seller_city IS NULL
        THEN 1 ELSE 0 END) AS missing_city,

    SUM(CASE WHEN seller_state IS NULL
        THEN 1 ELSE 0 END) AS missing_state

FROM raw.olist_sellers_dataset;

SELECT
    COUNT(*) AS total_locations,

    SUM(CASE WHEN geolocation_zip_code_prefix IS NULL
        THEN 1 ELSE 0 END) AS missing_zip,

    SUM(CASE WHEN geolocation_lat IS NULL
        THEN 1 ELSE 0 END) AS missing_latitude,

    SUM(CASE WHEN geolocation_lng IS NULL
        THEN 1 ELSE 0 END) AS missing_longitude,

    SUM(CASE WHEN geolocation_city IS NULL
        THEN 1 ELSE 0 END) AS missing_city

FROM raw.olist_geolocation_dataset;

SELECT
    COUNT(*) AS total_categories,

    SUM(CASE WHEN column1 IS NULL
        THEN 1 ELSE 0 END) AS missing_category_name,

    SUM(CASE WHEN column2 IS NULL
        THEN 1 ELSE 0 END) AS missing_english_translation

FROM raw.product_category_name_translation;