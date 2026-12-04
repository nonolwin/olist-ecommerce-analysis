# 02 Initial Data Exploration 

## Order status distribution 
Approximately 97% of orders have a delivered status. This means the dataset is predominantly composed of completed orders, making it suitable for investigating delivery performance.

## Missing delivery dates by order status
All shipped orders have missing customer delivery dates, which is understandable because they have not necessarily reached the customer.

## Eight delivered orders have missing delivery dates. These are potential data quality issues.
Six canceled orders have a delivery date recorded. These deserve further investigation.

## Late Deliveries 
A preliminary query identified 7,827 orders delivered after their estimated delivery dates. This represents approximately 8.11% of delivered orders with valid delivery timestamps. 

This is a useful starting KPI, but we don’t yet know whether this is good or bad compared with an industry benchmark. We also need to investigate how late those orders were. 

## Carrier delivery dates before purchase dates
Order_delivered_carrier_date is when the order was handed to the logistics partner after the customer purchases the order. Logically, the order should not be handed to the carrier before the customer purchases it. Some carrier timestamps are approximately 24 minutes earlier. However, there are records where the difference is much larger. This suggests that not all 166 records necessarily have the same explanation. Possible explanations include timestamp recording issues, differences in how events were recorded, or timezone inconsistencies.

## Customer delivery before carrier delivery
I have identified 23 affected orders. I would flag all orders as chronological inconsistencies. For the delivery-time analysis, these records should be excluded from calculations that rely on a valid sequence of delivery events. These deserve further investigation. Possible explanations include timestamp recording issues, differences in how events were recorded, or timezone inconsistencies.

## Review score distribution 
The dataset contains 99,224 review records. 5 stars reviews represent the largest category, while 14,575 reviews have scores of 1 or 2.

The average rating of 4.09 suggests generally positive customer feedback. However, approximately 15% of reviews are low ratings, meaning there is still a meaningful proportion of dissatisfied customers.  

## Multiple review records per order 

547 different orders have more than one review record. This does not automatically mean that the records are duplicates. These deserve further investigation.

# 03 Data Quality Checks 

## Validating table relationships 

The table relationship checks found no unmatched records between the main tables. This suggests that the key relationships required for the analysis are consistent. Two product categories were not available in the English translation table, but these do not affect the current delivery performance analysis.