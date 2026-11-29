-- 06. Purchase events by first-touch medium
-- Note: traffic_source.medium is the medium that FIRST acquired the user,
-- not the medium of the session where the purchase happened (not last-click).
-- Self-check: the purchases column sums to 5,692, matching query 02.

SELECT
  traffic_source.medium AS medium,
  COUNT(*)              AS purchases
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE event_name = 'purchase'
GROUP BY medium
ORDER BY purchases DESC;
