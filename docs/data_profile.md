# RETAIL DATA WAREHOUSE – DATA PROFILING REPORT

## 1. Project Overview

**Project Name:** Retail Data Warehouse (SCD Type 2)  
**Database:** retail_dwh  
**Dataset:** Brazilian E-Commerce Public Dataset (Olist)  
**Source Layer:** Raw  
**Tools Used:** SQL Server Management Studio (SSMS), VS Code, GitHub

### Objective

The objective of data profiling is to understand the quality, completeness and consistency of the raw data before transforming it into staging tables.

The following checks were performed:

1. Row Count Analysis
2. NULL Value Analysis
3. Duplicate Record Analysis
4. Orphan Record Analysis
5. Data Consistency Checks
6. Business-Level Data Exploration

---

# 2. ROW COUNT ANALYSIS

### Objective

To verify whether all nine CSV files were successfully imported into the SQL Server database.

### SQL Concepts Used

- SELECT
- COUNT(*)
- FROM

### Results

| Table Name | Total Records | Expected Records | Status |
|---|---:|---:|---|
| olist_customers_dataset | 99,441 | 99,441 | Match |
| olist_geolocation_dataset | 1,000,163 | 1,000,163 | Match |
| olist_order_items_dataset | 112,650 | 112,650 | Match |
| olist_order_payments_dataset | 103,886 | 103,886 | Match |
| olist_order_reviews_dataset | 99,224 | 99,224 | Match |
| olist_orders_dataset | 99,441 | 99,441 | Match |
| olist_products_dataset | 32,951 | 32,951 | Match |
| olist_sellers_dataset | 3,095 | 3,095 | Match |
| product_category_name_translation | 72 | 71 | Investigate |

**Total records across all nine tables: 1,550,923**

### Findings

- Eight tables match the expected dataset record counts.
- The category translation table contains 72 records instead of the expected 71.
- The additional record needs investigation to determine whether the CSV header was imported as data.

### Conclusion

The initial data ingestion appears successful for eight tables. The category translation table requires an additional validation check.

---

# 3. NULL VALUE ANALYSIS

### Objective

To identify missing values in important columns across all nine tables.

### SQL Concepts Used

- IS NULL
- WHERE
- CASE WHEN
- SUM()
- COUNT()

### 3.1 Customers Table

| Column | Missing Records |
|---|---:|
| customer_id | 0 |
| customer_unique_id | 0 |
| customer_city | 0 |
| customer_state | 0 |

**Finding:** No missing values were found in the checked customer columns.

### 3.2 Orders Table

| Column | Missing Records |
|---|---:|
| order_id | 0 |
| customer_id | 0 |
| order_status | 0 |
| order_approved_at | 160 |
| order_delivered_carrier_date | 1,783 |
| order_delivered_customer_date | 2,965 |

**Finding:**

The orders table contains missing timestamps.

These missing values are not automatically errors because orders can be canceled, shipped or still in processing.

Further investigation was performed by grouping missing delivery dates according to order status.

#### Delivery Date Analysis by Order Status

| Order Status | Total Orders | Missing Delivery Dates |
|---|---:|---:|
| delivered | 96,478 | 8 |
| shipped | 1,107 | 1,107 |
| canceled | 625 | 619 |
| unavailable | 609 | 609 |
| invoiced | 314 | 314 |
| processing | 301 | 301 |
| created | 5 | 5 |
| approved | 2 | 2 |
| **Total** | **99,441** | **2,965** |

#### Detailed Findings

- Most missing delivery dates belong to orders that have not been delivered.
- Eight orders marked as delivered have missing customer delivery timestamps.
- Six canceled orders have non-NULL customer delivery timestamps and require investigation.

#### Investigation of Eight Delivered Orders

| Metric | Result |
|---|---:|
| Total affected orders | 8 |
| Orders with carrier timestamp | 7 |
| Orders without carrier timestamp | 1 |
| Orders with customer delivery timestamp | 0 |

The average purchase-to-carrier interval for the seven orders with available timestamps was approximately 3.29 calendar days.

**Conclusion:**

Eight delivered orders have incomplete delivery tracking information. These records should be flagged for investigation during staging transformations.

### 3.3 Products Table

| Column | Missing Records |
|---|---:|
| product_id | 0 |
| product_category_name | 610 |
| product_weight_g | 2 |
| product_length_cm | 2 |
| product_height_cm | 2 |
| product_width_cm | 2 |

**Finding:**

- 610 products have missing category information.
- Two records have missing product weight.
- Two records have missing product dimensions.

**Business Impact:**

Missing product categories can affect category-level sales reporting. Missing product dimensions can affect shipping and logistics analysis.

### 3.4 Order Items Table

| Column | Missing Records |
|---|---:|
| order_id | 0 |
| product_id | 0 |
| seller_id | 0 |
| price | 0 |
| freight_value | 0 |

**Finding:** No missing values were found in the checked columns.

### 3.5 Order Payments Table

| Column | Missing Records |
|---|---:|
| order_id | 0 |
| payment_type | 0 |
| payment_value | 0 |

**Finding:** No missing values were found in the checked payment columns.

### 3.6 Order Reviews Table

| Column | Missing Records |
|---|---:|
| review_id | 0 |
| order_id | 0 |
| review_score | 0 |
| review_comment_message | 58,256 |

**Finding:**

58,256 reviews do not contain written comments.

This represents approximately 58.71% of all review records.

**Business Interpretation:**

Customers can provide a rating without writing a comment. Therefore, missing review comments should not automatically be treated as invalid records.

Review scores are still available for customer satisfaction analysis.

### 3.7 Sellers Table

| Column | Missing Records |
|---|---:|
| seller_id | 0 |
| seller_city | 0 |
| seller_state | 0 |

**Finding:** No missing values were found in the checked seller columns.

### 3.8 Geolocation Table

| Column | Missing Records |
|---|---:|
| geolocation_zip_code_prefix | 0 |
| geolocation_lat | 1,336 |
| geolocation_lng | 3 |
| geolocation_city | 0 |

**Finding:**

- 1,336 records have missing latitude values.
- Three records have missing longitude values.

**Business Impact:**

Incomplete geographical coordinates may affect location-based analysis and geographical mapping.

### 3.9 Category Translation Table

| Column | Missing Records |
|---|---:|
| column1 | 0 |
| column2 | 0 |

**Finding:** No missing values were found in either imported column.

Note: The columns are currently named column1 and column2 and should be renamed appropriately in staging.

---

# 4. DUPLICATE RECORD ANALYSIS

### Objective

To identify repeated records using the expected unique identifiers of each table.

### SQL Concepts Used

- GROUP BY
- HAVING
- COUNT(*)

### Results

| Table | Columns Checked | Result |
|---|---|---|
| Customers | customer_id | No duplicates |
| Orders | order_id | No duplicates |
| Products | product_id | No duplicates |
| Sellers | seller_id | No duplicates |
| Order Items | order_id, order_item_id | No duplicates |
| Payments | order_id, payment_sequential | No duplicates |
| Reviews | review_id | Duplicates found |
| Reviews | review_id, order_id | No duplicates |
| Category Translation | column1 | No duplicates |
| Geolocation | All five columns | Repeated records found |

### 4.1 Review ID Investigation

**Finding:**

Multiple review IDs appear more than once in the reviews table.

However, the combination of review_id and order_id did not return duplicates.

**Interpretation:**

Repeated review IDs require further investigation. The records should be compared using their order IDs, scores, comments and timestamps before deciding whether they represent duplicate or legitimate review records.

### 4.2 Geolocation Duplicate Investigation

**Finding:**

Repeated combinations were found across all five geolocation columns:

- geolocation_zip_code_prefix
- geolocation_lat
- geolocation_lng
- geolocation_city
- geolocation_state

Some combinations appeared multiple times.

**Interpretation:**

The geolocation table contains repeated coordinate records.

These should be investigated before deciding how to handle them in staging.

Note: Repeated ZIP codes alone are not considered duplicates because a ZIP code can have multiple geographical coordinates.

---

# 5. ORPHAN RECORD ANALYSIS

### Objective

To identify records that reference IDs which do not exist in their corresponding parent tables.

### SQL Concepts Used

- LEFT JOIN
- ON
- WHERE
- IS NULL

### Relationships to Validate

| Child Table | Parent Table | Relationship |
|---|---|---|
| Order Items | Orders | order_id |
| Order Items | Products | product_id |
| Order Items | Sellers | seller_id |
| Orders | Customers | customer_id |
| Payments | Orders | order_id |

### Current Status

Pending execution and validation.

No orphan record counts have been documented yet.

---

# 6. ADDITIONAL DATA QUALITY CHECKS

The following checks are planned to identify invalid or unusual values.

| Check | Purpose | Status |
|---|---|---|
| Unique order statuses | Understand available order statuses | Pending |
| Invalid review scores | Identify scores outside 1–5 | Pending |
| Negative product prices | Identify invalid prices | Pending |
| Negative freight values | Identify invalid shipping charges | Pending |
| Non-positive payment values | Investigate unusual payment amounts | Pending |
| Blank customer cities | Identify empty or whitespace-only values | Pending |
| Invalid delivery chronology | Identify delivery dates earlier than purchase dates | Pending |
| Category translation header | Investigate additional imported record | Pending |
| Canceled orders with delivery dates | Investigate six unusual records | Pending |

---

# 7. OVERALL DATA QUALITY OBSERVATIONS

Based on the checks performed so far, the following observations were identified.

### 1. Data Ingestion

Eight out of nine tables match the expected record counts. The category translation table contains one additional record requiring investigation.

### 2. Missing Values

Missing values were identified in orders, products, reviews and geolocation tables.

Some missing values are expected based on business processes, such as delivery dates for orders that have not been delivered.

### 3. Duplicate Records

The customer, order, product and seller identifiers passed their respective duplicate checks.

Repeated review IDs and geolocation combinations were identified and require further investigation.

### 4. Delivery Tracking

Eight delivered orders have missing actual delivery timestamps. Seven have carrier timestamps, while one is also missing its carrier timestamp.

### 5. Product Information

610 products have missing category information, which may affect product category reporting.

### 6. Customer Reviews

58,256 review records have missing written comments. However, their review scores are available.

### 7. Geographical Information

Missing latitude and longitude values may affect geographical analysis.

---

# 8. ACTION ITEMS BEFORE STAGING

The following activities must be completed before moving to the staging layer.

1. Investigate the additional category translation record.
2. Investigate eight delivered orders with missing delivery timestamps.
3. Investigate six canceled orders with delivery timestamps.
4. Inspect products with missing category information.
5. Investigate repeated review IDs.
6. Calculate the number of repeated geolocation records.
7. Complete orphan record checks.
8. Execute additional data consistency checks.
9. Finalize data quality observations.

---

# 9. CONCLUSION

The initial profiling exercise helped evaluate the completeness, uniqueness and consistency of the Olist raw dataset.

A total of 1,550,923 records were imported across nine tables.

The analysis identified missing timestamps, missing product categories, missing review comments, incomplete geographical coordinates, repeated review IDs and repeated geolocation records.

The raw layer will remain unchanged.