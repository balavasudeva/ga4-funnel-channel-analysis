-- 10. Session conversion rate, December 2020
-- GA4 has no global session id: ga_session_id (inside event_params) is only unique per user,
-- so a unique session = user_pseudo_id + ga_session_id.
-- Result: 133,368 sessions | 2,116 sessions with a purchase | 1.59% session conversion
-- (about 12 events per session; weekday sessions run roughly 30% above weekends)

WITH events AS (
  SELECT
    PARSE_DATE('%Y%m%d', event_date) AS date,
    event_name,
    CONCAT(user_pseudo_id, '-',
      CAST((SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS STRING)
    ) AS session_id
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201201' AND '20201231'
),
counts AS (
  SELECT
    COUNT(DISTINCT session_id) AS sessions,
    COUNT(DISTINCT CASE WHEN event_name = 'purchase' THEN session_id END) AS purchase_sessions
  FROM events
)
SELECT
  sessions,
  purchase_sessions,
  ROUND(SAFE_DIVIDE(purchase_sessions, sessions) * 100, 2) AS session_conversion_pct
FROM counts;
