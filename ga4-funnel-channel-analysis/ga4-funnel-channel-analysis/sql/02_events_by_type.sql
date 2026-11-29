-- 02. Events by type
-- Which events are recorded, and how often? (event-level counts)
-- Key funnel events: view_item 386,068 | add_to_cart 58,543 | begin_checkout 38,757
--                    add_shipping_info 19,722 | add_payment_info 13,899 | purchase 5,692

SELECT
  event_name,
  COUNT(*) AS events
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
GROUP BY event_name
ORDER BY events DESC;
