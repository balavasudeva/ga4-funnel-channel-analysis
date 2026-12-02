-- 14. Session-level (within-visit) purchase funnel, strict
-- One row per session with 0/1 flags per step (MAX(CASE ...)), then a session counts at a step
-- only if it also did every earlier step in the SAME session (chained AND).
-- Result: 77,020 sessions viewed a product -> 15,173 added to cart (19.7%)
--         -> 5,959 began checkout (39.3%) -> 2,848 purchased (47.8%) | 3.7% view-to-purchase per session
-- Compare with the user funnel (09): cart -> checkout is 77.4% for users but 39.3% within a session,
-- so many users add to cart in one visit and check out in a later one.

WITH session_events AS (
  SELECT
    CONCAT(user_pseudo_id, '-',
      CAST((SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS STRING)
    ) AS session_id,
    event_name
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE event_name IN ('view_item', 'add_to_cart', 'begin_checkout', 'purchase')
),
session_flags AS (
  SELECT
    session_id,
    MAX(CASE WHEN event_name = 'view_item'      THEN 1 ELSE 0 END) AS viewed,
    MAX(CASE WHEN event_name = 'add_to_cart'    THEN 1 ELSE 0 END) AS carted,
    MAX(CASE WHEN event_name = 'begin_checkout' THEN 1 ELSE 0 END) AS checked_out,
    MAX(CASE WHEN event_name = 'purchase'       THEN 1 ELSE 0 END) AS purchased
  FROM session_events
  WHERE session_id IS NOT NULL
  GROUP BY session_id
)
SELECT
  COUNTIF(viewed = 1)                                                     AS s1_viewed,
  COUNTIF(viewed = 1 AND carted = 1)                                      AS s2_carted,
  COUNTIF(viewed = 1 AND carted = 1 AND checked_out = 1)                  AS s3_checkout,
  COUNTIF(viewed = 1 AND carted = 1 AND checked_out = 1 AND purchased = 1) AS s4_purchased
FROM session_flags;
