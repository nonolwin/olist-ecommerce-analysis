-- 03 Data quality checks 

-- 1. Further investigation of delivery timestamp inconsistencies

-- Canceled orders with recorded delivery dates 
-- Calculate how many days passed between the purchase date and the recorded delivery date
SELECT 
 order_id, 
 order_status, 
 order_purchase_timestamp, 
 order_delivered_customer_date,
 ROUND(
(EXTRACT(EPOCH FROM (
 order_delivered_customer_date - order_purchase_timestamp
)) / 86400):: numeric, 0) AS days_until_delivery -- why divide by 86400
FROM orders 
WHERE order_status = 'canceled'
 AND order_delivered_customer_date IS NOT NULL;


-- Delivered orders without recorded delivery dates 
SELECT
 order_id, 
 order_status, 
 order_purchase_timestamp,
 order_approved_at,
 order_delivered_carrier_date,
 order_delivered_customer_date
FROM orders 
WHERE order_status = 'delivered'
 AND order_delivered_customer_date IS NULL;

-- Carrier delivery before purchase timestamp: 166 rows 
-- Step 1: Calculate the time difference
SELECT 
 order_id, 
 order_status, 
 order_purchase_timestamp, 
 order_delivered_carrier_date,
 ROUND(
 (EXTRACT(EPOCH FROM (
 order_purchase_timestamp - order_delivered_carrier_date
 )) / 60)::numeric, 2
 ) AS minutes_before_purchase
FROM orders
WHERE order_delivered_carrier_date < order_purchase_timestamp
ORDER BY minutes_before_purchase DESC;

-- Step 2: Summarize the differences 
SELECT
 COUNT(*) AS affected_orders, 
 ROUND(AVG(EXTRACT(EPOCH FROM(
 order_purchase_timestamp - order_delivered_carrier_date
 )) / 60)::numeric, 2) average_minutes_before_purchase, 
 ROUND(MAX(EXTRACT(EPOCH FROM(
 order_purchase_timestamp - order_delivered_carrier_date
 )) / 60)::numeric, 2) maximum_minutes_before_purchase
FROM orders 
WHERE order_delivered_carrier_date < order_purchase_timestamp;

 
-- Customer delivery before carrier delivery: 23 rows 
SELECT * 
FROM orders
WHERE order_delivered_customer_date < order_delivered_carrier_date;

-- Calculate the difference in hours or days
SELECT
    order_id,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    ROUND(
        (EXTRACT(EPOCH FROM (
            order_delivered_carrier_date - order_delivered_customer_date
        )) / 3600)::numeric, 2  -- why divided by 3600?
    ) AS hours_before_carrier_date
FROM orders
WHERE order_delivered_customer_date < order_delivered_carrier_date
ORDER BY hours_before_carrier_date DESC;

-- 2. Further investigation of multiple reivews and duplicate review IDs
SELECT 
 order_id, 
 COUNT(*) AS total_reviews 
FROM order_reviews
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY total_reviews DESC;

-- Inspect the acutal records
SELECT * 
FROM order_reviews 
WHERE order_id IN (
 SELECT order_id 
 FROM order_reviews 
 GROUP BY order_id
 HAVING COUNT(*) > 1
)
ORDER BY order_id;

-- Inspect duplicate review IDs
SELECT 
 review_id, 
 COUNT(*) AS occurances
FROM order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1;

-- inspect some examples
SELECT *
FROM order_reviews
WHERE review_id IN (
    SELECT review_id
    FROM order_reviews
    GROUP BY review_id
    HAVING COUNT(*) > 1
)
ORDER BY review_id;

SELECT
    review_id,
    COUNT(*) AS total_records,
    COUNT(DISTINCT order_id) AS different_orders,
    COUNT(DISTINCT review_score) AS different_scores
FROM order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY total_records DESC;

-- check whether repeated review IDs have different review content
SELECT
    review_id,
    COUNT(DISTINCT review_comment_message) AS different_messages,
    COUNT(DISTINCT review_comment_title) AS different_titles,
    COUNT(DISTINCT review_score) AS different_scores
FROM order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1;



-- 2. Validating table relationships 
-- Check for orders without a matching customer 
SELECT 
 o.order_id, 
 o.customer_id
FROM orders o 
LEFT JOIN customers c
 ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Check for order items without a matching order 
SELECT 
 oi.order_id, 
 oi.order_item_id
FROM order_items oi 
LEFT JOIN orders o 
 ON oi.order_id = o.order_id 
WHERE o.order_id IS NULL;

-- Check for payments without a matcing order 
SELECT 
 p.order_id
FROM order_payments p 
LEFT JOIN orders o 
 ON p.order_id = o.order_id 
WHERE o.order_id IS NULL;


-- Check for reviews without a matching order
SELECT 
 r.order_id
FROM order_reviews r 
LEFT JOIN orders o 
 ON r.order_id = o.order_id 
WHERE o.order_id IS NULL;


-- Check for order items without a matching product 
SELECT 
 oi.order_id, 
 oi.product_id 
FROM order_items oi 
LEFT JOIN products p 
 ON oi.product_id = p.product_id 
WHERE p.product_id IS NULL;


-- Check for order items without a matching seller
SELECT
    oi.order_id,
    oi.seller_id
FROM order_items oi
LEFT JOIN sellers s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;

-- Find product categories without an English translation
SELECT DISTINCT
    p.product_category_name
FROM products p
LEFT JOIN product_category_translation t
    ON p.product_category_name = t.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND t.product_category_name IS NULL;

-- Count products belonging to categories without translations
SELECT
 p.product_category_name,
 COUNT(*) AS total_products
FROM products p 
LEFT JOIN product_category_translation t
 ON p.product_category_name = t.product_category_name
WHERE p.product_category_name IS NOT NULL
 AND t.product_category_name IS NULL
GROUP BY p.product_category_name;


-- Check duplicate customer IDs
SELECT
    customer_id,
    COUNT(*) AS occurrences
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Check duplicate order IDs
SELECT
    order_id,
    COUNT(*) AS occurrences
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Check duplicate order and item combinations
SELECT
    order_id,
    order_item_id,
    COUNT(*) AS occurrences
FROM order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

-- check duplicate product IDs
SELECT
 product_id, 
 COUNT(*) AS occurrences 
FROM products 
GROUP BY product_id
HAVING COUNT(*) > 1;

-- Check duplicate seller IDs
SELECT 
 seller_id, 
 COUNT(*) AS occurences
FROM sellers
GROUP BY seller_id 
HAVING COUNT(*) > 1;

-- Check duplicate order and payment combinations 
SELECT 
 order_id, 
 payment_sequential,
 COUNT(*) AS occurences 
FROM order_payments
GROUP BY order_id, payment_sequential 
HAVING COUNT(*) > 1; 