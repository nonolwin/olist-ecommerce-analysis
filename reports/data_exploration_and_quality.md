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

## Canceled orders with recorded delivery dates
Six canceled orders have recorded customer delivery timestamps. Since their order status is still marked as canceled, it is unclear whether these orders were actually delivered or whether the timestamps reflect another process. I will exclude them from delivery performance calculations based on delivered orders while retaining the original records.

## Delivered orders without recorded delivery dates
Eight orders are marked as delivered but have no recorded customer delivery timestamp. Since the actual delivery date is required to calculate delivery time and delivery performance, these orders will be excluded from calculations that require this information. The original records will remain unchanged.

## Orders with multiple review records
547 orders have more than one review record. Having multiple reviews does not necessarily indicate duplication, as some records contain different review scores or comments. I will retain these records and aggregate review scores at the order level using the average score, while also keeping the number of reviews per order.

## Repeated review IDs
789 distinct review IDs appear more than once. Some repeated IDs are associated with different orders despite having identical review content. Since it is unclear which order association is correct, I will not automatically delete or reassign these records. They will be flagged for further investigation, and repeated review IDs will not be counted multiple times in the customer satisfaction analysis.

## Carrier delivery before purchase timestamp
166 orders have a carrier delivery timestamp earlier than their purchase timestamp. Although timezone differences could potentially explain small discrepancies, the observed differences include periods much larger than a few hours. These records will be excluded from analyses that rely on a valid carrier handover timestamp. Other timestamps will be assessed separately before being used.

## Customer delivery before carrier delivery
23 orders have a customer delivery timestamp earlier than their carrier delivery timestamp. The differences range from less than an hour to several days, making timezone differences an insufficient explanation for all cases. These records will be excluded from calculations of carrier-to-customer delivery time. However, they may still be included in overall delivery performance calculations if their purchase, customer delivery and estimated delivery timestamps are valid.



## Canceled orders with recorded delivery dates
For the six canceled orders, we cannot confidently conclude that they were actually delivered. The status might have been updated incorrectly, or the timestamps might reflect another process.

## Delivered orders without recorded delivery dates 
For the eight delivered orders without delivery dates,  we cannot confidently conclude that they were actually delivered. The status might have been updated incorrectly, or the timestamps might reflect another process.

## Validating table relationships 
The table relationship checks found no unmatched records between the main tables. This suggests that the key relationships required for the analysis are consistent. Two product categories were not available in the English translation table, but these do not affect the current delivery performance analysis.

