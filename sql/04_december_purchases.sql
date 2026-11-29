-- 04. Purchases in December 2020
-- _TABLE_SUFFIX limits the scan to December's daily tables only (faster and cheaper).
-- Result: 2,434 purchases, about 43% of all 5,692 purchases in the 3-month period.

SELECT
  COUNT(*) AS purchases
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201201' AND '20201231'
  AND event_name = 'purchase';
