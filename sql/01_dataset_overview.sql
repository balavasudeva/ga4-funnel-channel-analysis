-- 01. Dataset overview
-- How big is the GA4 sample? Events, unique users and days covered.
-- Result: 4,295,584 events | 270,154 users | 92 days (2020-11-01 to 2021-01-31)

SELECT
  COUNT(*)                       AS event_count,
  COUNT(DISTINCT user_pseudo_id) AS user_count,
  COUNT(DISTINCT event_date)     AS day_count
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`;
