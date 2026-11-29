-- 09. User-level purchase funnel
-- Counts unique users who EVER performed each step in the period
-- (not a strict step-by-step path within one session).
-- Result: 61,252 viewed -> 12,545 added to cart -> 9,715 began checkout -> 4,419 purchased
-- Step conversion: 20.5% -> 77.4% -> 45.5% | overall view-to-purchase: 7.2%

WITH funnel AS (
  SELECT
    COUNT(DISTINCT CASE WHEN event_name = 'view_item'      THEN user_pseudo_id END) AS viewed_item,
    COUNT(DISTINCT CASE WHEN event_name = 'add_to_cart'    THEN user_pseudo_id END) AS added_to_cart,
    COUNT(DISTINCT CASE WHEN event_name = 'begin_checkout' THEN user_pseudo_id END) AS began_checkout,
    COUNT(DISTINCT CASE WHEN event_name = 'purchase'       THEN user_pseudo_id END) AS purchased
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
)
SELECT
  viewed_item,
  added_to_cart,
  began_checkout,
  purchased,
  ROUND(SAFE_DIVIDE(added_to_cart,  viewed_item)    * 100, 1) AS view_to_cart_pct,
  ROUND(SAFE_DIVIDE(began_checkout, added_to_cart)  * 100, 1) AS cart_to_checkout_pct,
  ROUND(SAFE_DIVIDE(purchased,      began_checkout) * 100, 1) AS checkout_to_purchase_pct,
  ROUND(SAFE_DIVIDE(purchased,      viewed_item)    * 100, 1) AS view_to_purchase_pct
FROM funnel;
