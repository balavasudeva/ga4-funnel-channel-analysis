-- 07. User conversion rate by first-touch medium
-- users       = unique users acquired by the medium
-- purchasers  = of those, users with at least one purchase
--               (CASE returns NULL for non-purchase rows; COUNT DISTINCT skips NULLs)
-- A CTE is used because an alias cannot be reused in the same SELECT.
-- Caveat: see query 08. About 15% of users appear under more than one medium,
-- so these rates are directional.

WITH channel_users AS (
  SELECT
    traffic_source.medium AS medium,
    COUNT(DISTINCT user_pseudo_id) AS users,
    COUNT(DISTINCT CASE WHEN event_name = 'purchase' THEN user_pseudo_id END) AS purchasers
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  GROUP BY medium
)
SELECT
  medium,
  users,
  purchasers,
  ROUND(SAFE_DIVIDE(purchasers, users) * 100, 2) AS conversion_rate_pct
FROM channel_users
ORDER BY conversion_rate_pct DESC;
