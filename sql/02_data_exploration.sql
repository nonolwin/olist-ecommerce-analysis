-- 02 Data Exploration
-- Initial exploration to understand the dataset and identify potential issues.

-- 1. Basic dataset overview 
-- check the number of records in the main tables
SELECT 'orders' AS table_name, COUNT(*) AS rows
FROM orders

UNION ALL

SELECT 'customers', COUNT(*)
FROM customers

UNION ALL

SELECT 'reviews', COUNT(*)
FROM order_reviews;



-- 2. Order exploration 
-- Check order status distribution
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- Check missing delivery dates by status
SELECT
    order_status,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (
        WHERE order_delivered_customer_date IS NULL
    ) AS missing_delivery_dates
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;



-- 3. Delivery date exploration 
-- Identify canceled orders with a delivery date recorded
SELECT * 
FROM orders
WHERE order_status = 'canceled' AND
  order_delivered_customer_date IS NOT NULL;

-- Identify delivered orders with missing delivery dates
SELECT * 
FROM orders 
WHERE order_status = 'delivered' AND
  order_delivered_customer_date IS NULL;

-- Identify actual delivery dates before purchase dates
SELECT *
FROM orders
WHERE
    order_delivered_customer_date <
    order_purchase_timestamp;

-- check whether the actual delivery date exceeds the estimated delivery date
SELECT 
 order_id, 
 order_delivered_customer_date, 
 order_estimated_delivery_date
FROM orders
WHERE
    order_delivered_customer_date >
    order_estimated_delivery_date;

-- Calculate the overall late delivery percentage
-- Only delivered orders with both dates available are included
SELECT 
 COUNT(*) AS total_delivered_orders, 
 COUNT(*) FILTER (
WHERE order_delivered_customer_date > 
 order_estimated_delivery_date
 ) AS late_delivery,
 ROUND(
  100.0 * COUNT(*) FILTER (
WHERE order_delivered_customer_date >
 order_estimated_delivery_date
  ) / COUNT(*), 2
 ) AS late_delivery_percentage
FROM orders
WHERE order_status = 'delivered'
 AND order_delivered_customer_date IS NOT NULL 
 AND order_estimated_delivery_date IS NOT NULL; 

-- Identify approval data before purchase date
SELECT *  
FROM orders 
WHERE order_approved_at < order_purchase_timestamp;

-- Identify carrier delivery dates before purchase dates
SELECT *  
FROM orders 
WHERE order_delivered_carrier_date < order_purchase_timestamp;


-- Identify customer delivery dates before carrier delivery dates
SELECT *
FROM orders
WHERE order_delivered_customer_date <
      order_delivered_carrier_date;



-- 4. Review exploration 
-- Check review score distribution
SELECT
    review_score,
    COUNT(*) AS total_reviews
FROM order_reviews
GROUP BY review_score
ORDER BY review_score;

-- Calculate overall average review score
SELECT 
 ROUND(AVG(review_score), 2) AS avg_review_score, 
 COUNT(*) AS total_reviews 
FROM order_reviews;

-- Calculate the percentage of low ratings (1-2)
SELECT 
 COUNT(*) AS total_reviews, 
 COUNT(*) FILTER (
WHERE review_score <= 2
 ) AS low_reviews, 
 ROUND(
100.0 * COUNT(*) FILTER (
WHERE review_score <= 2
 ) / COUNT(*), 2
 ) AS low_review_percentage
FROM order_reviews;

-- Identify orders with multiple review records
SELECT 
 order_id, 
 COUNT(*) AS total_reviews
FROM order_reviews 
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY total_reviews DESC;