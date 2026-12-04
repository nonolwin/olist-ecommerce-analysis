-- 03 Data quality checks 

-- 1. Further investigation of the dataset
-- To be completed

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