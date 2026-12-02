-- 12. Add-to-cart rate by product (top 15 most-viewed products)
-- items is a list inside each event. FROM table, UNNEST(items) AS item joins each event
-- to its own products, giving one row per product (rows multiply, like a join).
-- Products with fewer than 1,000 viewers are excluded to avoid small-sample noise.
-- Result: cart rates range from 16.7% (YouTube Icon Tee Grey, 12,696 viewers) to 33.1%
-- (Google Land & Sea Cotton Cap); median of the top 15 = 26.4%.

WITH product_users AS (
  SELECT
    item.item_name,
    COUNT(DISTINCT CASE WHEN event_name = 'view_item'   THEN user_pseudo_id END) AS viewers,
    COUNT(DISTINCT CASE WHEN event_name = 'add_to_cart' THEN user_pseudo_id END) AS adders
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`,
       UNNEST(items) AS item
  WHERE event_name IN ('view_item', 'add_to_cart')
  GROUP BY item.item_name
)
SELECT
  item_name,
  viewers,
  adders,
  ROUND(SAFE_DIVIDE(adders, viewers) * 100, 1) AS cart_rate_pct
FROM product_users
WHERE viewers >= 1000
ORDER BY viewers DESC
LIMIT 15;
