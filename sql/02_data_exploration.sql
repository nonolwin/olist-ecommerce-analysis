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

-- 6 canceled orders have a delivery date recorded
-- checking those orders 
SELECT * 
FROM orders
WHERE order_status = 'canceled' AND
  order_delivered_customer_date IS NOT NULL;

-- 8 delivered orders have missing values 
SELECT * 
FROM orders 
WHERE order_status = 'delivered' AND
  order_delivered_customer_date IS NULL;

-- Check date inconsistencies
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

-- actucal delivery date exceeds estimated delivery date 
-- let's verify properly 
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

-- check approval data before purchase date
SELECT *  
FROM orders 
WHERE order_approved_at < order_purchase_timestamp

-- check carrier delivery before purchase date
SELECT *  
FROM orders 
WHERE order_delivered_carrier_date < order_purchase_timestamp


-- Customer delivery before carrier delivery
SELECT *
FROM orders
WHERE order_delivered_customer_date <
      order_delivered_carrier_date;

-- Check the review score distribution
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

-- Calculate the percentage of low ratings 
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
FROM order_reviews

-- check whether an order have multiple review records 
SELECT 
 order_id, 
 COUNT(*) AS total_reviews
FROM order_reviews 
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY total_reviews DESC;

-- also inspect the acutal records
SELECT * 
FROM order_reviews 
WHERE order_id IN (
 SELECT order_id 
 FROM order_reviews 
 GROUP BY order_id
 HAVING COUNT(*) > 1
)
ORDER BY order_id;

-- inspect duplicate review IDs
SELECT 
 review_id, 
 COUNT(*) AS occurances
FROM order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1;