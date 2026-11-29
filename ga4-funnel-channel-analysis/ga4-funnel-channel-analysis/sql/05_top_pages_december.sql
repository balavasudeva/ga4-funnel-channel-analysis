-- 05. Top 10 pages by page views, December 2020
-- page_title lives inside the nested event_params list, so it is pulled out
-- with a subquery over UNNEST(event_params).

SELECT
  (SELECT value.string_value
   FROM UNNEST(event_params)
   WHERE key = 'page_title') AS page_title,
  COUNT(*) AS views
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201201' AND '20201231'
  AND event_name = 'page_view'
GROUP BY page_title
ORDER BY views DESC
LIMIT 10;
