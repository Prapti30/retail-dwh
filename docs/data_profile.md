# RETAIL DATA WAREHOUSE – COMPLETE DATA PROFILING REPORT

## 1. Project Overview

| Attribute | Details |
|---|---|
| Project Name | Retail Data Warehouse (SCD Type 2) |
| Database | retail_dwh |
| Dataset | Brazilian E-Commerce Public Dataset (Olist) |
| Source Layer | Raw |
| Database Tool | Microsoft SQL Server Management Studio |
| Development Tool | VS Code |
| Version Control | GitHub |
| Query Language | T-SQL |

### Objective

The objective of data profiling is to understand the quality, completeness, consistency and reliability of the raw dataset before transforming it into staging tables.

The following activities were performed:

1. Row Count Analysis
2. NULL Value Analysis
3. Duplicate Record Analysis
4. Orphan Record Analysis
5. Data Consistency Checks
6. Business-Level Data Investigation

---

# 2. ROW COUNT ANALYSIS

### Objective

To verify whether all nine CSV files were successfully imported into the SQL Server database.

### SQL Concepts Used

- SELECT
- COUNT(*)
- FROM

### Results

| Table Name | Actual Records | Expected Records | Status |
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

**Total records imported: 1,550,923**

### Findings

- Eight tables match the expected dataset record counts.
- The category translation table contains one additional record.
- Further investigation confirmed that the additional record is the original CSV header.

**Conclusion:**

The data ingestion was successful. However, the category translation table requires header-row handling during staging.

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

## 3.1 Customers Table

| Column | Missing Records |
|---|---:|
| customer_id | 0 |
| customer_unique_id | 0 |
| customer_city | 0 |
| customer_state | 0 |

**Finding:** No missing values were identified in the checked customer columns.

## 3.2 Orders Table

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

These missing values are not automatically errors because orders may be canceled, shipped or still in processing.

Further investigation was performed by grouping missing delivery dates according to order status.

### Delivery Date Analysis by Order Status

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

### Investigation of Delivered Orders

Eight orders marked as delivered were found to have missing customer delivery timestamps.

| Metric | Result |
|---|---:|
| Total affected orders | 8 |
| Orders with carrier timestamp | 7 |
| Orders without carrier timestamp | 1 |
| Orders with customer delivery timestamp | 0 |
| Average purchase-to-carrier interval | 3.29 calendar days |

**Additional Findings:**

- Seven orders had carrier handover timestamps.
- One order was missing both carrier handover and customer delivery timestamps.
- All eight orders had estimated delivery dates.
- The actual customer delivery duration cannot be calculated for these records.

**Conclusion:**

These eight orders indicate incomplete delivery tracking information and should be flagged for further investigation during staging.

### Canceled Order Investigation

Six canceled orders were identified with actual customer delivery timestamps.

These records also contained carrier handover timestamps.

**Finding:**

The records have unusual order histories because they are marked as canceled despite containing delivery tracking information.

Possible explanations include cancellation after shipment or unusual order status histories.

**Conclusion:**

These six records require further investigation. They should not automatically be considered incorrect or deleted.

## 3.3 Products Table

| Column | Missing Records |
|---|---:|
| product_id | 0 |
| product_category_name | 610 |
| product_weight_g | 2 |
| product_length_cm | 2 |
| product_height_cm | 2 |
| product_width_cm | 2 |

**Findings:**

- 610 products have missing category information.
- Two records have missing weight.
- Two records have missing length, height and width.

**Business Impact:**

Missing categories can affect category-level sales reports. Missing dimensions can affect shipping and logistics analysis.

**Action:**

Preserve these products and handle missing attributes through appropriate staging rules.

## 3.4 Order Items Table

| Column | Missing Records |
|---|---:|
| order_id | 0 |
| product_id | 0 |
| seller_id | 0 |
| price | 0 |
| freight_value | 0 |

**Finding:** No missing values were found in the checked columns.

## 3.5 Order Payments Table

| Column | Missing Records |
|---|---:|
| order_id | 0 |
| payment_type | 0 |
| payment_value | 0 |

**Finding:** No missing values were found in the checked payment columns.

## 3.6 Order Reviews Table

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

Customers can submit a rating without writing a comment. Therefore, missing comments should not automatically be treated as invalid records.

Review scores remain available for customer satisfaction analysis.

## 3.7 Sellers Table

| Column | Missing Records |
|---|---:|
| seller_id | 0 |
| seller_city | 0 |
| seller_state | 0 |

**Finding:** No missing values were identified in the checked seller columns.

## 3.8 Geolocation Table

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

Incomplete coordinates may affect geographical mapping and location-based analysis.

## 3.9 Category Translation Table

| Column | Missing Records |
|---|---:|
| column1 | 0 |
| column2 | 0 |

**Finding:** No missing values were found in either imported column.

The columns are currently named column1 and column2 and should be renamed appropriately during staging.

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
| Reviews | review_id | Duplicates initially identified; final count pending |
| Reviews | review_id, order_id | No duplicates found |
| Category Translation | column1 | No duplicates found |
| Geolocation | All five columns | Repeated records found |

## 4.1 Review ID Investigation

Repeated review IDs were identified in the initial duplicate check.

However, the combination of review_id and order_id did not return duplicates.

A subsequent detailed inspection did not display matching records in the captured result.

**Conclusion:**

The review ID results require a final recheck before deciding whether repeated review IDs represent legitimate records or duplicate data.

No review records have been removed.

## 4.2 Geolocation Duplicate Investigation

The geolocation table contains repeated combinations across all five columns:

- geolocation_zip_code_prefix
- geolocation_lat
- geolocation_lng
- geolocation_city
- geolocation_state

### Actual Results

| Metric | Result |
|---|---:|
| Duplicate Groups | 128,270 |
| Rows in Duplicate Groups | 390,424 |
| Extra Duplicate Rows | 262,154 |

**Interpretation:**

- 128,270 unique combinations appear more than once.
- 390,424 records belong to those repeated groups.
- 262,154 records are additional copies beyond one record per group.

**Business Impact:**

Repeated geographical records may increase storage and inflate results when joining the geolocation table with other tables.

**Action:**

Use ROW_NUMBER() during staging to identify repeated combinations and retain one representative record per identical combination, after validating the intended deduplication rule.

---

# 5. ORPHAN RECORD ANALYSIS

### Objective

To identify records that reference IDs which do not exist in their corresponding parent tables.

### SQL Concepts Used

- LEFT JOIN
- ON
- WHERE
- IS NULL

### Results

| Child Table | Parent Table | Relationship | Orphan Count |
|---|---|---|---:|
| Order Items | Orders | order_id | 0 |
| Order Items | Products | product_id | 0 |
| Order Items | Sellers | seller_id | 0 |
| Orders | Customers | customer_id | 0 |
| Payments | Orders | order_id | 0 |
| Reviews | Orders | order_id | Pending confirmation |

### Findings

Five relationship checks returned zero orphan records.

This indicates that the checked child records have matching parent records.

The review-to-orders relationship still needs a final count query.

**Conclusion:**

No orphan records were identified in the five confirmed relationships.

---

# 6. CATEGORY TRANSLATION INVESTIGATION

### Objective

To investigate why the category translation table contains one additional record.

### Actual Finding

The following record was found in the table:

| column1 | column2 |
|---|---|
| product_category_name | product_category_name_english |

This is the original CSV header imported as a data record.

### Results

| Metric | Count |
|---|---:|
| Total Imported Rows | 72 |
| Actual Category Records | 71 |
| Extra Header Records | 1 |

**Action During Staging:**

- Exclude the imported header row.
- Rename column1 to product_category_name.
- Rename column2 to product_category_name_english.

The raw table will remain unchanged.

---

# 7. ADDITIONAL DATA QUALITY INVESTIGATION

## 7.1 Payment Values

The payment investigation screenshot showed eight zero-value payment records.

The visible payment types included:

- not_defined
- voucher

**Finding:**

Zero-value payment records require further investigation to understand whether they represent valid voucher transactions or other unusual payment scenarios.

The total count of non-positive payments still requires final confirmation.

## 7.2 Product Categories

610 products have NULL category names.

These records should be retained in staging and assigned an appropriate missing-category classification if required for reporting.

## 7.3 Product Dimensions

Two records have missing weight and dimension attributes.

These should be flagged for further investigation.

## 7.4 Delivery Tracking

Eight delivered orders have missing customer delivery timestamps.

Six canceled orders have delivery timestamps.

These records require investigation before creating delivery performance metrics.

---

# 8. ADDITIONAL DATA CONSISTENCY CHECKS

The following checks have been identified but still require final result validation.

| Check | Purpose | Status |
|---|---|---|
| Unique order statuses | Identify available order statuses | Completed: 8 statuses found |
| Invalid review scores | Identify scores outside 1–5 | Pending |
| Negative product prices | Identify invalid prices | Pending |
| Negative freight values | Identify invalid shipping charges | Pending |
| Non-positive payment values | Investigate zero and negative payments | Initial zero-value records observed |
| Blank customer cities | Identify blank or whitespace-only values | Pending |
| Invalid delivery chronology | Identify delivery before purchase | Pending |
| Product categories without translations | Identify missing translations | Pending |
| Duplicate review IDs | Confirm repeated review records | Pending final validation |
| Orphan review records | Validate review-to-order relationship | Pending final validation |

---

# 9. OVERALL DATA QUALITY FINDINGS

Based on the profiling and investigation completed so far, the following issues were identified.

| Area | Finding | Action |
|---|---|---|
| Data ingestion | One extra category header record | Exclude during staging |
| Orders | 2,965 missing delivery dates | Investigate by order status |
| Delivered orders | 8 missing actual delivery timestamps | Flag for investigation |
| Canceled orders | 6 have delivery timestamps | Investigate unusual order histories |
| Products | 610 missing categories | Handle missing categories |
| Products | 2 records with missing dimensions | Flag missing attributes |
| Reviews | 58,256 missing comments | Preserve ratings |
| Reviews | Repeated review IDs initially identified | Revalidate |
| Geolocation | 262,154 extra repeated rows | Deduplicate in staging |
| Geolocation | Missing coordinates | Handle incomplete locations |
| Payments | Zero-value records observed | Investigate payment types |
| Relationships | Five orphan checks returned zero | No issue identified in checked relationships |

---



# 11. CONCLUSION

The data profiling exercise evaluated the completeness, uniqueness, consistency and relationships of the Olist raw dataset.

A total of 1,550,923 records were imported across nine raw tables.

The analysis identified missing delivery timestamps, missing product categories, missing review comments, incomplete geographical coordinates, repeated geolocation records, repeated review IDs requiring validation and an additional CSV header record in the category translation table.

The orphan checks performed on five table relationships returned zero records.

The analysis also identified unusual order histories involving delivered orders with missing delivery timestamps and canceled orders with actual delivery timestamps.

These findings will guide the staging transformation process.

The raw layer will remain unchanged to preserve the original source data.

Data cleaning and transformation will be performed in the staging layer using SQL Server.



