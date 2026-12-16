/*
================================================================================
PROJECT       : Retail Data Warehouse
DATASET       : Brazilian E-Commerce (Olist)
PHASE         : Stage 1 - Raw Data Profiling
DATABASE      : retail_dwh
================================================================================

OBJECTIVE:
1. Analyze total record counts across all raw tables.
2. Identify missing and NULL values.
3. Identify duplicate records using primary and composite keys.
4. Identify orphan records and validate table relationships.
5. Investigate unusual order statuses and delivery inconsistencies.
6. Validate product category translations.
7. Identify invalid business values and data quality issues.

PURPOSE:
To understand the quality, completeness, consistency, and reliability
of the raw dataset before proceeding with staging transformations.
================================================================================
*/

-- Select the Retail Data Warehouse database.
USE retail_dwh;


-- =============================================================================
-- 1. ROW COUNT ANALYSIS
-- =============================================================================
-- OBJECTIVE:
-- Determine the total number of records available in each raw table.
-- This establishes the baseline dataset size and helps identify unexpected
-- differences in record volumes before performing further profiling.


-- 1.1 Customer Records
SELECT COUNT(*) AS total_customers
FROM raw.olist_customers_dataset;


-- 1.2 Geolocation Records
SELECT COUNT(*) AS total_geolocation_records
FROM raw.olist_geolocation_dataset;


-- 1.3 Order Item Records
SELECT COUNT(*) AS total_order_items
FROM raw.olist_order_items_dataset;


-- 1.4 Payment Records
SELECT COUNT(*) AS total_payments
FROM raw.olist_order_payments_dataset;


-- 1.5 Review Records
SELECT COUNT(*) AS total_reviews
FROM raw.olist_order_reviews_dataset;


-- 1.6 Order Records
SELECT COUNT(*) AS total_orders
FROM raw.olist_orders_dataset;


-- 1.7 Product Records
SELECT COUNT(*) AS total_products
FROM raw.olist_products_dataset;


-- 1.8 Seller Records
SELECT COUNT(*) AS total_sellers
FROM raw.olist_sellers_dataset;


-- 1.9 Product Category Translation Records
SELECT COUNT(*) AS total_categories
FROM raw.product_category_name_translation;



-- =============================================================================
-- 2. MISSING VALUE ANALYSIS
-- =============================================================================
-- OBJECTIVE:
-- Identify NULL values in important columns across all raw tables.
-- Missing values may affect joins, aggregations, reporting, and downstream
-- data transformations.


-- 2.1 Customer Table: Check missing customer information
-- Identifies missing customer identifiers and geographical information.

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


-- 2.2 Orders Table: Check missing order information
-- Identifies missing order identifiers, customer references, order statuses,
-- and important order lifecycle timestamps.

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


-- 2.3 Products Table: Check missing product information
-- Identifies missing product identifiers, category information, and physical
-- dimensions required for product analysis and shipping calculations.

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


-- 2.4 Order Items Table: Check missing order item information
-- Identifies missing order, product, seller, price, and freight information.
-- These fields are important for sales and shipping analysis.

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


-- 2.5 Order Items Table: Repeat missing value validation
-- Repeats the order item completeness check for comparison with the
-- previous profiling execution.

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


-- 2.6 Payments Table: Check missing payment information
-- Identifies missing order references, payment methods, and payment amounts.

SELECT
    COUNT(*) AS total_payments,

    SUM(CASE WHEN order_id IS NULL
        THEN 1 ELSE 0 END) AS missing_order_id,

    SUM(CASE WHEN payment_type IS NULL
        THEN 1 ELSE 0 END) AS missing_payment_type,

    SUM(CASE WHEN payment_value IS NULL
        THEN 1 ELSE 0 END) AS missing_payment_value

FROM raw.olist_order_payments_dataset;


-- 2.7 Reviews Table: Check missing review information
-- Identifies missing review identifiers, order references, review scores,
-- and customer feedback messages.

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


-- 2.8 Sellers Table: Check missing seller information
-- Identifies missing seller identifiers and geographical information.

SELECT
    COUNT(*) AS total_sellers,

    SUM(CASE WHEN seller_id IS NULL
        THEN 1 ELSE 0 END) AS missing_seller_id,

    SUM(CASE WHEN seller_city IS NULL
        THEN 1 ELSE 0 END) AS missing_city,

    SUM(CASE WHEN seller_state IS NULL
        THEN 1 ELSE 0 END) AS missing_state

FROM raw.olist_sellers_dataset;


-- 2.9 Geolocation Table: Check missing geographical information
-- Identifies missing ZIP code prefixes, latitude, longitude, and city values.
-- These fields are important for geographical analysis and location mapping.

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


-- 2.10 Category Translation Table: Check missing category mappings
-- Identifies missing Portuguese category names and their English translations.
-- The source columns are currently referenced as column1 and column2.

SELECT
    COUNT(*) AS total_categories,

    SUM(CASE WHEN column1 IS NULL
        THEN 1 ELSE 0 END) AS missing_category_name,

    SUM(CASE WHEN column2 IS NULL
        THEN 1 ELSE 0 END) AS missing_english_translation

FROM raw.product_category_name_translation;



-- =============================================================================
-- 3. DUPLICATE RECORD ANALYSIS
-- =============================================================================
-- OBJECTIVE:
-- Identify duplicate records using expected unique identifiers and
-- composite keys.
--
-- Duplicate records can cause incorrect aggregations, inflated counts,
-- and inaccurate reporting.


-- 3.1 Check duplicate Customer IDs
-- Customer ID is expected to uniquely identify each customer record.

SELECT
    customer_id,
    COUNT(*) AS total_count
FROM raw.olist_customers_dataset
GROUP BY customer_id
HAVING COUNT(*) > 1;


-- 3.2 Check duplicate Order IDs
-- Order ID is expected to uniquely identify each order record.

SELECT
    order_id,
    COUNT(*) AS total_count
FROM raw.olist_orders_dataset
GROUP BY order_id
HAVING COUNT(*) > 1;


-- 3.3 Check duplicate Product IDs
-- Product ID is expected to uniquely identify each product.

SELECT
    product_id,
    COUNT(*) AS total_count
FROM raw.olist_products_dataset
GROUP BY product_id
HAVING COUNT(*) > 1;


-- 3.4 Check duplicate Seller IDs
-- Seller ID is expected to uniquely identify each seller.

SELECT
    seller_id,
    COUNT(*) AS total_count
FROM raw.olist_sellers_dataset
GROUP BY seller_id
HAVING COUNT(*) > 1;


-- 3.5 Check duplicate Order Items
-- Uses the combination of order_id and order_item_id to identify duplicates.
-- An order can contain multiple items, so order_id alone is not sufficient.

SELECT
    order_id,
    order_item_id,
    COUNT(*) AS total_count
FROM raw.olist_order_items_dataset
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;


-- 3.6 Check duplicate Payment Records
-- Uses order_id and payment_sequential as a composite identifier.
-- This helps identify repeated payment sequence records within an order.

SELECT
    order_id,
    payment_sequential,
    COUNT(*) AS total_count
FROM raw.olist_order_payments_dataset
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1;


-- 3.7 Check duplicate Review IDs
-- Identifies review identifiers appearing more than once.

SELECT
    review_id,
    COUNT(*) AS total_count
FROM raw.olist_order_reviews_dataset
GROUP BY review_id
HAVING COUNT(*) > 1;


-- 3.8 Check duplicate Review and Order ID combinations
-- Identifies repeated combinations of review_id and order_id.
-- This provides an additional check beyond reviewing review_id alone.

SELECT
    review_id,
    order_id,
    COUNT(*) AS total_count
FROM raw.olist_order_reviews_dataset
GROUP BY review_id, order_id
HAVING COUNT(*) > 1;


-- 3.9 Check duplicate Category Translations
-- Identifies Portuguese category names appearing multiple times.

SELECT
    column1,
    COUNT(*) AS total_count
FROM raw.product_category_name_translation
GROUP BY column1
HAVING COUNT(*) > 1;


-- 3.10 Check exact duplicate Geolocation Records
-- Uses all available geographical attributes to identify identical records.
-- Multiple records for the same ZIP code can be valid if their coordinates
-- or geographical details differ.

SELECT
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state,
    COUNT(*) AS total_count
FROM raw.olist_geolocation_dataset
GROUP BY
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
HAVING COUNT(*) > 1;



-- =============================================================================
-- 4. ORDER STATUS AND DELIVERY INVESTIGATION
-- =============================================================================
-- OBJECTIVE:
-- Analyze order statuses and investigate missing delivery information.
-- This helps distinguish expected NULL values from potential data quality
-- issues based on the order lifecycle.


-- 4.1 Analyze order counts by status and missing delivery dates
-- Groups orders by their current status and counts records without a
-- customer delivery timestamp.
-- Missing delivery dates may be expected for canceled or pending orders.

SELECT
    order_status,
    COUNT(*) AS total_orders,

    SUM(
        CASE
            WHEN order_delivered_customer_date IS NULL
            THEN 1 ELSE 0
        END
    ) AS missing_delivery_dates

FROM raw.olist_orders_dataset
GROUP BY order_status
ORDER BY total_orders DESC;


-- 4.2 Identify products with missing category information
-- Returns product IDs and their category values for further investigation.

SELECT
    product_id,
    product_category_name
FROM raw.olist_products_dataset
WHERE product_category_name IS NULL;


-- 4.3 Identify geolocation records with missing coordinates
-- Returns records where either latitude or longitude is unavailable.
-- Such records may affect geographical reporting and location mapping.

SELECT *
FROM raw.olist_geolocation_dataset
WHERE geolocation_lat IS NULL
   OR geolocation_lng IS NULL;


-- 4.4 Retrieve order lifecycle information
-- Displays order timestamps to support investigation of delivery timelines,
-- approval delays, and missing date values.

SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date

FROM raw.olist_orders_dataset;


-- 4.5 Investigate delivered orders with missing customer delivery dates
-- Calculates the number of days between order purchase and carrier handover.
-- Filters for orders marked as delivered but having no customer delivery date.
-- Such records require investigation because the status and timestamp
-- information may be inconsistent.

SELECT
    order_id,
    order_status,

    DATEDIFF(
        DAY,
        order_purchase_timestamp,
        order_delivered_carrier_date
    ) AS days_to_carrier,

    order_delivered_customer_date,
    order_estimated_delivery_date

FROM raw.olist_orders_dataset

WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NULL;



-- =============================================================================
-- 5. ORPHAN RECORD ANALYSIS
-- =============================================================================
-- OBJECTIVE:
-- Identify records that reference another table but do not have a matching
-- parent record.
--
-- LEFT JOIN returns all records from the primary table.
-- Filtering for NULL values in the joined table identifies unmatched records.
--
-- Orphan records may cause incomplete joins and inaccurate reporting.


-- 5.1 Identify Order Items without matching Orders
-- Checks whether every order item has a corresponding order record.

SELECT COUNT(*) AS orphan_orders
FROM raw.olist_order_items_dataset oi
LEFT JOIN raw.olist_orders_dataset o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;


-- 5.2 Identify Order Items without matching Products
-- Checks whether every order item references an existing product.

SELECT COUNT(*) AS orphan_products
FROM raw.olist_order_items_dataset oi
LEFT JOIN raw.olist_products_dataset p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;


-- 5.3 Identify Order Items without matching Sellers
-- Checks whether every order item references an existing seller.

SELECT COUNT(*) AS orphan_sellers
FROM raw.olist_order_items_dataset oi
LEFT JOIN raw.olist_sellers_dataset s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;


-- 5.4 Identify Orders without matching Customers
-- Checks whether every order references an existing customer record.

SELECT COUNT(*) AS orphan_customers
FROM raw.olist_orders_dataset o
LEFT JOIN raw.olist_customers_dataset c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- 5.5 Identify Payments without matching Orders
-- Checks whether every payment record is associated with an existing order.

SELECT COUNT(*) AS orphan_payment_orders
FROM raw.olist_order_payments_dataset p
LEFT JOIN raw.olist_orders_dataset o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL;



-- =============================================================================
-- 6. CANCELED ORDER INVESTIGATION
-- =============================================================================
-- OBJECTIVE:
-- Investigate canceled orders that have a customer delivery timestamp.
--
-- A canceled order would generally not be expected to have a completed
-- customer delivery timestamp.
--
-- These records require further investigation to determine whether they
-- represent inconsistent statuses or unusual business scenarios.


SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date

FROM raw.olist_orders_dataset

WHERE order_status = 'canceled'
  AND order_delivered_customer_date IS NOT NULL

ORDER BY order_delivered_customer_date;



-- =============================================================================
-- 7. CATEGORY TRANSLATION INVESTIGATION
-- =============================================================================
-- OBJECTIVE:
-- Examine the product category translation dataset.
--
-- This investigation helps validate the source data and identify potential
-- CSV import issues before using category translations in transformations.


-- 7.1 View all category translation records
-- Displays the complete mapping between original category names
-- and their English translations.

SELECT *
FROM raw.product_category_name_translation
ORDER BY column1;


-- 7.2 Check whether the CSV header was imported as a data row
-- Identifies records containing column headers as actual table values.
-- This can happen when the CSV header is accidentally imported as data.

SELECT *
FROM raw.product_category_name_translation
WHERE column1 = 'product_category_name'
   OR column2 = 'product_category_name_english';



-- =============================================================================
-- 8. MISSING PRODUCT CATEGORY INVESTIGATION
-- =============================================================================
-- OBJECTIVE:
-- Retrieve products without category information.
--
-- Includes product dimensions and weight to provide additional context
-- during investigation and potential data handling decisions.


SELECT
    product_id,
    product_category_name,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm

FROM raw.olist_products_dataset

WHERE product_category_name IS NULL;



-- =============================================================================
-- 9. GEOLOCATION DUPLICATE SUMMARY
-- =============================================================================
-- OBJECTIVE:
-- Quantify duplicate geolocation records.
--
-- The inner query identifies duplicate groups using all geographical
-- attributes.
--
-- The outer query calculates:
-- 1. Total number of duplicate groups.
-- 2. Total rows belonging to duplicate groups.
-- 3. Number of extra duplicate rows beyond the first occurrence.
--
-- COALESCE ensures that zero is returned instead of NULL when no
-- duplicate groups are identified.


SELECT
    COUNT(*) AS duplicate_groups,

    COALESCE(SUM(total_count), 0)
        AS rows_in_duplicate_groups,

    COALESCE(SUM(total_count - 1), 0)
        AS extra_duplicate_rows

FROM
(
    SELECT COUNT(*) AS total_count

    FROM raw.olist_geolocation_dataset

    GROUP BY
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state

    HAVING COUNT(*) > 1

) AS duplicate_summary;



-- =============================================================================
-- 10. BUSINESS VALUE AND DATA VALIDATION CHECKS
-- =============================================================================
-- OBJECTIVE:
-- Identify invalid or unexpected business values that may affect
-- downstream analytics and reporting.


-- 10.1 Identify all available order statuses
-- Retrieves distinct order statuses to understand the different stages
-- of the order lifecycle represented in the dataset.

SELECT DISTINCT order_status
FROM raw.olist_orders_dataset
ORDER BY order_status;


-- 10.2 Identify invalid review scores
-- Review scores are expected to fall within the range of 1 to 5.
-- Returns records containing values outside this range.

SELECT *
FROM raw.olist_order_reviews_dataset
WHERE review_score < 1
   OR review_score > 5;


-- 10.3 Identify negative product prices
-- Product prices should not normally be negative.
-- Returns order item records containing negative price values.

SELECT *
FROM raw.olist_order_items_dataset
WHERE price < 0;


-- 10.4 Identify negative shipping charges
-- Freight charges should not normally be negative.
-- Returns records containing negative freight values.

SELECT *
FROM raw.olist_order_items_dataset
WHERE freight_value < 0;


-- 10.5 Identify zero or negative payment values
-- Checks for payment records with zero or negative transaction amounts.
-- Such records require investigation to determine whether they are valid
-- business transactions or data quality issues.

SELECT *
FROM raw.olist_order_payments_dataset
WHERE payment_value <= 0;


-- 10.6 Identify NULL or blank customer cities
-- Checks for both NULL values and empty or whitespace-only city names.
-- This provides a more comprehensive check than checking NULL values alone.

SELECT *
FROM raw.olist_customers_dataset
WHERE customer_city IS NULL
   OR LTRIM(RTRIM(customer_city)) = '';


-- 10.7 Identify delivery dates before purchase dates
-- Checks whether the actual customer delivery timestamp occurs before
-- the order purchase timestamp.
--
-- Such records indicate potential chronological inconsistencies
-- in the order lifecycle data.

SELECT *
FROM raw.olist_orders_dataset
WHERE order_delivered_customer_date
      < order_purchase_timestamp;


