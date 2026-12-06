-- 04 Prepare delivery data 

CREATE OR REPLACE VIEW analysis_delivery_orders AS

SELECT
    o.order_id,
    o.customer_id,
    c.customer_unique_id,
    c.customer_state,

    o.order_purchase_timestamp,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,

    -- Actual delivery time in days
    ROUND(
        (EXTRACT(EPOCH FROM (
            o.order_delivered_customer_date -
            o.order_purchase_timestamp
        )) / 86400)::numeric,
        2
    ) AS delivery_days,

    -- Delivery performance
    CASE
        WHEN o.order_estimated_delivery_date IS NULL
            THEN NULL
        WHEN o.order_delivered_customer_date >
             o.order_estimated_delivery_date
            THEN 'Late'
        ELSE 'On time'
    END AS delivery_status,

    -- Carrier timestamp validity
    CASE
        WHEN o.order_delivered_carrier_date IS NULL
            THEN 'Missing'
        WHEN o.order_delivered_carrier_date <
             o.order_purchase_timestamp
            THEN 'Invalid'
        ELSE 'Valid'
    END AS carrier_timestamp_status,

    -- Carrier-to-customer delivery time
    CASE
        WHEN o.order_delivered_carrier_date >=
             o.order_purchase_timestamp
         AND o.order_delivered_customer_date >=
             o.order_delivered_carrier_date
        THEN ROUND(
            (EXTRACT(EPOCH FROM (
                o.order_delivered_customer_date -
                o.order_delivered_carrier_date
            )) / 86400)::numeric,
            2
        )
        ELSE NULL
    END AS carrier_to_customer_days

FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp IS NOT NULL
  AND o.order_delivered_customer_date IS NOT NULL;


-- Validate new dataset
-- 1. Number of records and unique orders 
SELECT
 COUNT(*) AS total_rows, 
 COUNT(DISTINCT order_id) AS unique_orders
FROM analysis_delivery_orders;
-- These two numbers should be equal because we want one row per order.

-- 2. Check delivery status
SELECT 
 delivery_status, 
 COUNT(*) AS total_orders
FROM analysis_delivery_orders
GROUP BY delivery_status;

-- 3. Check carrier timestamp validity 
SELECT 
 carrier_timestamp_status,
 COUNT(*) AS total_orders
FROM analysis_delivery_orders
GROUP BY carrier_timestamp_status;