-- 08. Data-quality check: users with more than one first-touch medium
-- Why: in query 07 the per-medium user counts summed to 328,574,
-- but the dataset has only 270,154 users (query 01).
-- Result: 41,164 of 270,154 users (15.2%) appear under more than one medium.

WITH user_mediums AS (
  SELECT
    user_pseudo_id,
    COUNT(DISTINCT traffic_source.medium) AS medium_count
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  GROUP BY user_pseudo_id
)
SELECT
  COUNT(*) AS total_users,
  SUM(CASE WHEN medium_count > 1 THEN 1 ELSE 0 END) AS multi_medium_users
FROM user_mediums;
