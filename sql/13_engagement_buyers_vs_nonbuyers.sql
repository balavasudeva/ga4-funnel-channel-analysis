-- 13. Engagement time: buyers vs non-buyers (whole period, per user)
-- engagement_time_msec sits in event_params (int_value, milliseconds); summed per user, / 60000 = minutes.
-- MAX(CASE ... THEN 1 ELSE 0 END) flags whether a user EVER purchased.
-- APPROX_QUANTILES(x, 100)[OFFSET(50)] = median (engagement time is heavily skewed).
-- Self-checks: 265,735 + 4,419 = 270,154 users; 4,419 buyers = purchasers in the user funnel (09).
-- Result: buyers median 17.6 min (avg 23.5) | non-buyers median 0.2 min = ~12 s (avg 1.4)

WITH user_engagement AS (
  SELECT
    user_pseudo_id,
    SUM((SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'engagement_time_msec')) / 60000 AS engaged_minutes,
    MAX(CASE WHEN event_name = 'purchase' THEN 1 ELSE 0 END) AS is_buyer
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  GROUP BY user_pseudo_id
)
SELECT
  CASE WHEN is_buyer = 1 THEN 'Buyers' ELSE 'Non-buyers' END AS user_type,
  COUNT(*) AS users,
  ROUND(AVG(engaged_minutes), 1) AS avg_minutes,
  ROUND(APPROX_QUANTILES(engaged_minutes, 100)[OFFSET(50)], 1) AS median_minutes
FROM user_engagement
GROUP BY user_type;
