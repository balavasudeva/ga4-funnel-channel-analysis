-- 03. Events per month
-- event_date is stored as text ('20201201'), so it is converted with PARSE_DATE
-- before being bucketed into months with DATE_TRUNC.

SELECT
  DATE_TRUNC(PARSE_DATE('%Y%m%d', event_date), MONTH) AS month,
  COUNT(*) AS events
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
GROUP BY month
ORDER BY month;
