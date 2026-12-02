-- 11. Monthly cohort retention
-- Cohort = the month a user was first seen in the data.
-- Retention = % of the cohort active again N months later.
-- Window functions: MIN() OVER (PARTITION BY user) finds each user's first month;
-- FIRST_VALUE() OVER (PARTITION BY cohort ORDER BY months_since) gets the cohort size.
-- Self-check: cohort sizes 79,421 + 99,664 + 91,069 = 270,154 (all users, each in exactly one cohort).
-- Result: Nov cohort 100 -> 5.9% -> 1.5% | Dec cohort 100 -> 2.5% | Jan cohort 100
-- Caveat: data starts 1 Nov 2020, so the Nov cohort includes users first active before November.

WITH user_months AS (
  SELECT DISTINCT
    user_pseudo_id,
    DATE_TRUNC(PARSE_DATE('%Y%m%d', event_date), MONTH) AS month
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
),
cohorts AS (
  SELECT
    user_pseudo_id,
    month,
    MIN(month) OVER (PARTITION BY user_pseudo_id) AS cohort_month
  FROM user_months
),
cohort_counts AS (
  SELECT
    cohort_month,
    DATE_DIFF(month, cohort_month, MONTH) AS months_since,
    COUNT(DISTINCT user_pseudo_id) AS users
  FROM cohorts
  GROUP BY cohort_month, months_since
)
SELECT
  cohort_month,
  months_since,
  users,
  ROUND(SAFE_DIVIDE(users,
        FIRST_VALUE(users) OVER (PARTITION BY cohort_month ORDER BY months_since)
  ) * 100, 1) AS retention_pct
FROM cohort_counts
ORDER BY cohort_month, months_since;
