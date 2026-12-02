# GA4 E-commerce Funnel & Channel Analysis (BigQuery SQL)

An analysis of Google Analytics 4 e-commerce data in BigQuery. It asks three things: which acquisition channels bring buyers, how efficiently each channel converts, and where users drop out of the purchase funnel.

**Tools:** BigQuery (GoogleSQL) · GA4 BigQuery export schema
**Data:** [`bigquery-public-data.ga4_obfuscated_sample_ecommerce`](https://developers.google.com/analytics/bigquery/web-ecommerce-demo-dataset). This is the Google Merchandise Store sample: obfuscated GA4 event export data from 1 Nov 2020 to 31 Jan 2021.
**Dashboard:** [Looker Studio report](https://datastudio.google.com/reporting/0603d888-a46e-41bf-9aa0-41953035d230): daily trend, user funnel and channel conversion

---

## Key findings

1. **About 4 in 5 product viewers never add to cart.** Only 20.5% of users who viewed a product added one to their cart. That makes it the largest leak in the funnel.
2. **More than half of checkout starters don't buy.** 45.5% of users who began checkout completed a purchase. Overall, 7.2% of product viewers became buyers.
   Within a single visit, only 39.3% of carting sessions start checkout, vs 77.4% of carting users over time: many shoppers return later to finish.
3. **Volume ≠ efficiency.** Organic search brought the most buyers (1,323), but referral converted best among named channels: 1.85% vs 1.18% for organic, about 1.6× higher. Paid search (cpc) had the lowest conversion rate (0.98%).
4. **December was the peak month.** It accounted for 2,434 of 5,692 purchases (about 43%) in the 3-month window.
5. **Event counts overstate funnel leakage.** At event level, checkout → purchase looks like 14.7%. At user level it is 45.5%, because users repeat checkout events. The funnel should be measured on users.
6. **Few users return, and holiday shoppers return least.** 5.9% of the November cohort were active again in December, vs 2.5% of the December cohort in January.
7. **Most non-buyers leave almost immediately.** The median non-buyer engages for about 12 seconds in total, vs 17.6 minutes for the median buyer.

---

## Dataset overview

| Metric | Value |
|---|---|
| Events | 4,295,584 |
| Users (`user_pseudo_id`) | 270,154 |
| Days | 92 |
| Purchase events | 5,692 |

## 1. User-level purchase funnel
Unique users who performed each step at least once in the period ([`09_user_funnel.sql`](sql/09_user_funnel.sql)).

| Step | Users | Step conversion | Drop-off |
|---|---|---|---|
| Viewed a product | 61,252 | — | — |
| Added to cart | 12,545 | 20.5% | **79.5%** |
| Began checkout | 9,715 | 77.4% | 22.6% |
| Purchased | 4,419 | 45.5% | **54.5%** |

**Overall view → purchase: 7.2%.** Only 22.7% of all users ever viewed a product page.

### Event-level vs user-level
| Step | Event-level | User-level |
|---|---|---|
| View → cart | 15.2% | 20.5% |
| Checkout → purchase | 14.7% | 45.5% |

Event-level ratios come from [`02_events_by_type.sql`](sql/02_events_by_type.sql). Repeated events (several product views, retried checkouts) inflate the denominators, so event ratios understate how many people actually progress.

### Within a single session
A strict session funnel counts a visit at a step only if it also completed every earlier step **in the same session** ([`14_session_funnel.sql`](sql/14_session_funnel.sql)).

| Step | Sessions | Session step rate | User step rate |
|---|---|---|---|
| Viewed a product | 77,020 | — | — |
| Added to cart | 15,173 | 19.7% | 20.5% |
| Began checkout | 5,959 | **39.3%** | **77.4%** |
| Purchased | 2,848 | 47.8% | 45.5% |

- **Cart → checkout is where the two views split.** 77.4% of users who add to cart eventually start checkout, but only 39.3% do so in the same visit. Many shoppers use the cart as a "save for later" and come back in a separate session. This makes cart persistence, abandoned-cart emails and remarketing more important than any single-visit fix.
- View → cart is almost identical at user and session level (19.7% vs 20.5%). That decision is mostly made within one visit, which supports fixing the product pages themselves (section 6).
- Overall, 3.7% of product-viewing sessions end in a purchase in the same visit, vs 7.2% of product-viewing users across the period.

## 2. Channels: volume and conversion
Medium = `traffic_source.medium`, the medium that **first acquired** the user (first-touch, not last-click).

| Medium | Purchase events | Users | Purchasers | Conversion rate |
|---|---|---|---|---|
| organic | 1,572 | 112,358 | 1,323 | 1.18% |
| referral | 1,258 | 55,495 | 1,026 | **1.85%** |
| (none) / direct | 1,251 | 75,951 | 1,054 | 1.39% |
| cpc | 166 | 15,528 | 152 | 0.98% |
| (data deleted) | 839 | 18,204 | 688 | 3.78% |
| <Other> | 606 | 51,038 | 499 | 0.98% |

Sources: [`06_purchases_by_medium.sql`](sql/06_purchases_by_medium.sql), [`07_conversion_by_medium.sql`](sql/07_conversion_by_medium.sql).

- Organic leads on **volume**, while referral leads on **efficiency** among named channels.
- Organic's 1,572 purchases came from 1,323 purchasers, so some buyers purchased more than once.
- `(data deleted)` and `<Other>` are placeholders in the obfuscated dataset. Together they account for about 25% of purchases, and they are reported separately because they can't be acted on.

## 3. Seasonality
December 2020 had **2,434 purchases**, about 43% of all purchases in the Nov–Jan window ([`04_december_purchases.sql`](sql/04_december_purchases.sql)). This is consistent with holiday-season demand.

The daily trend in the dashboard shows purchasers peaking in mid-December. After about 19 December, traffic held steady while purchasers dropped sharply, so conversion fell. This is consistent with holiday shipping cut-offs (a hypothesis to test).

## 4. Sessions and session conversion (December 2020)
A unique session is `user_pseudo_id` + `ga_session_id`, because `ga_session_id` is only unique per user ([`10_session_conversion_december.sql`](sql/10_session_conversion_december.sql)).

| Metric | Value |
|---|---|
| Sessions | 133,368 |
| Sessions with a purchase | 2,116 |
| **Session conversion rate** | **1.59%** |
| Events per session | about 12 |

- **Weekday traffic is about 30% higher than weekends.** Every December weekend dipped (e.g. Sat–Sun 5–6 Dec: 3,510 and 3,339 sessions vs about 4,800–6,000 on weekdays), and the peak was Tue 8 Dec (7,588 sessions). This suggests weekday scheduling for email and campaigns.
- **Session conversion (1.59%) vs the user funnel (7.2%):** the two rates use different units, denominators and periods. One is all December sessions, including browsing-only visits; the other is users who viewed a product, across the 3 months and all their visits. Any conversion rate should be quoted with its numerator, denominator and period.

## 5. Monthly cohort retention
Users are grouped by the month they were first seen. Retention is the % of each cohort active again 1 or 2 months later ([`11_cohort_retention.sql`](sql/11_cohort_retention.sql)).

| Cohort (first seen) | Users | Month 0 | Month 1 | Month 2 |
|---|---|---|---|---|
| Nov 2020 | 79,421 | 100% | 5.9% | 1.5% |
| Dec 2020 | 99,664 | 100% | 2.5% | — |
| Jan 2021 | 91,069 | 100% | — | — |

- **Retention is low.** Most visitors come once, which is plausible for a merchandise store where many visits are for a specific item or gift.
- **The December cohort retained less than half as well as November's** in its first month (2.5% vs 5.9%). The holiday surge brought many one-time shoppers, so December traffic growth didn't translate into a returning audience.
- Self-check: the cohort sizes sum to 270,154, every user in the dataset, each in exactly one cohort.
- Caveat: the data starts on 1 Nov 2020, so the November cohort includes users first active before November ("first seen in the data", not necessarily new). Month-1 retention for December and January cohorts also falls in different calendar months (Jan vs Feb), so seasonality affects the comparison.

## 6. Add-to-cart rate by product
Users who added a product to cart ÷ users who viewed it, for the 15 most-viewed products (min. 1,000 viewers). Products come from the nested `items` list via `UNNEST(items)` ([`12_cart_rate_by_product.sql`](sql/12_cart_rate_by_product.sql)).

| Product | Viewers | Adders | Cart rate |
|---|---|---|---|
| Super G Unisex Joggers | 14,713 | 3,471 | 23.6% |
| Google Zip Hoodie F/C | 13,869 | 3,539 | 25.5% |
| Google Navy Speckled Tee | 13,696 | 3,527 | 25.8% |
| **YouTube Icon Tee Grey** | **12,696** | **2,122** | **16.7%** |
| Google Campus Bike Eco Tee | 11,339 | 3,063 | 27.0% |
| Google Land & Sea Cotton Cap | 10,796 | 3,569 | **33.1%** |
| **YouTube Icon Tee Charcoal** | **10,700** | **1,998** | **18.7%** |
| YouTube Leather Strap Hat Black | 10,543 | 3,198 | 30.3% |
| **Google Land & Sea French Terry** | **10,201** | **1,904** | **18.7%** |
| Android SM S/F18 Sticker Sheet | 10,007 | 2,886 | 28.8% |

- The median cart rate among the top 15 is **26.4%**. Three high-traffic products sit well below it: **YouTube Icon Tee Grey (16.7%)**, **YouTube Icon Tee Charcoal (18.7%)** and **Google Land & Sea French Terry (18.7%)**.
- **Both YouTube Icon Tee colours underperform**, which points to something about that product page (price, sizing information, images) rather than one variant.
- **Opportunity sizing:** if YouTube Icon Tee Grey reached the median rate (26.4%), about **1,230 more users** would have added it to cart over the period (12,696 × (26.4% − 16.7%)). This is a rough upper bound, not a forecast.
- Product-level rates are not directly comparable to the 20.5% user-level funnel rate: a user who views several products counts as a viewer of each.

## 7. Engagement: buyers vs non-buyers
Total engaged time per user over the period, from `engagement_time_msec` in `event_params` ([`13_engagement_buyers_vs_nonbuyers.sql`](sql/13_engagement_buyers_vs_nonbuyers.sql)).

| User type | Users | Median engaged time | Average engaged time |
|---|---|---|---|
| Buyers | 4,419 | **17.6 min** | 23.5 min |
| Non-buyers | 265,735 | **0.2 min (about 12 s)** | 1.4 min |

- **Half of all non-buyers engage for about 12 seconds or less.** Most of the non-converting audience bounces almost immediately, so the conversion problem starts before product pages, with the first impression of landing pages.
- Averages sit well above medians in both groups (a few very long sessions skew them), so medians are used for comparison.
- This is correlation, not causation: buying itself takes time (browsing, cart, checkout), so long engagement is partly a *result* of purchasing, not proof that more time causes purchases.
- Self-checks: the groups sum to 270,154 users, and the 4,419 buyers match the purchasers in the user funnel (query 09).

## 8. Most viewed pages (December 2020)
Page views by `page_title`, extracted from `event_params` with `UNNEST` ([`05_top_pages_december.sql`](sql/05_top_pages_december.sql)).

| Page | Views |
|---|---|
| Home | 81,646 |
| Shopping Cart | 30,848 |
| Apparel (category) | 28,579 |
| Google Online Store | 28,272 |
| Men's / Unisex Apparel | 19,098 |
| Sale | 14,579 |
| Google Dino Game Tee | 11,711 |

- The **Shopping Cart is the 2nd most viewed page**, yet 54.5% of users who begin checkout don't purchase. That suggests heavy cart revisiting without completion.
- Navigation and category pages dominate the top 10. Only one product page appears (Google Dino Game Tee).

---

## Recommendations

These are based on the findings above. The data is an obfuscated sample, so treat them as hypotheses to test rather than final conclusions.

1. **Fix the product page → cart step first.** It is the largest leak: 79.5% of product viewers never add to cart. Section 6 identifies where to start: high-traffic products with low cart rates, led by the YouTube Icon Tee (Grey 16.7%, Charcoal 18.7% vs a 26.4% median). Test price and size-guide visibility, images and the add-to-cart button on those pages first.
2. **Reduce checkout abandonment.** 54.5% of users who begin checkout don't purchase, and the Shopping Cart is the 2nd most viewed page. Event-level counts show drop-off at both the shipping and payment steps, so check for unexpected shipping costs and payment friction, and offer guest checkout. Abandoned-checkout emails can recover some of these users.
3. **Grow referral.** It has the best conversion among named channels (1.85%, about 1.6× organic). Next analysis: which referral sites (`traffic_source.source`) bring buyers, to prioritise partnerships.
4. **Review paid search (cpc).** It has the lowest conversion rate (0.98%) and only 2.9% of purchases. Check keyword intent and landing-page relevance. A full verdict needs cost data (ROAS/CPA), which this dataset does not include.
5. **Clean up attribution tracking.** 25% of purchases sit under placeholder mediums and 15.2% of users map to multiple first-touch mediums. In a real implementation, audit UTM tagging and channel definitions before using channel numbers for budget decisions.
6. **Plan around seasonality.** December produced about 43% of purchases in the period. Launch holiday campaigns and inventory planning early, and compare any December result against the December baseline, not against Nov/Jan.
7. **Re-engage holiday first-timers.** Only 2.5% of December's new users came back in January. A January win-back campaign (email/remarketing) aimed at December first-time visitors and buyers is a direct test of whether they can be retained.
8. **Fix the first impression.** With half of non-buyers engaging for about 12 seconds or less, review landing pages by traffic source (load speed, message match with the ad or link that brought users in, clear next step) before optimising deeper funnel steps.

---

## Data quality notes

- **Users with multiple first-touch mediums.** The per-medium user counts sum to 328,574, not the 270,154 total users. Checking this showed that **41,164 users (15.2%)** are associated with more than one medium ([`08_data_quality_multi_medium_users.sql`](sql/08_data_quality_multi_medium_users.sql)). This is not expected in clean GA4 data, and Google notes that the obfuscated sample has limited internal consistency. **Channel conversion rates are therefore directional, not exact.**
- **Placeholder values.** `(data deleted)`, `<Other>` and NULL appear because the dataset is obfuscated.
- **Self-checks used:** purchase events by medium sum to 5,692 (matches the total). Funnel steps decrease monotonically. Purchasers (4,419) are fewer than purchase events (5,692).

## Method notes

- **First-touch attribution.** `traffic_source` in the GA4 export is the user's first acquisition source. The channel analysis answers *"which channels acquire users who later buy?"*, not *"which session drove the purchase?"*.
- **Funnel definitions.** The user funnel (09) counts a user at a step if they performed that event at least once in the period. The session funnel (14) requires every earlier step in the same session, but does not check the order of events within the visit.
- **Cost-aware querying.** Queries read only the needed columns, and they use `_TABLE_SUFFIX` to scan only the required daily tables. (`LIMIT` does not reduce bytes scanned in BigQuery.)

## SQL techniques used
`COUNT(DISTINCT …)` · conditional counting with `COUNT(DISTINCT CASE WHEN … THEN user_pseudo_id END)` · CTEs (`WITH`) · window functions (`MIN() OVER`, `FIRST_VALUE() OVER`) · `DATE_DIFF` · user-level flags with `MAX(CASE …)` · medians with `APPROX_QUANTILES` · `SAFE_DIVIDE` · `PARSE_DATE` + `DATE_TRUNC` · wildcard tables with `_TABLE_SUFFIX` · nested data with `UNNEST(event_params)` and `UNNEST(items)` · RECORD fields (`traffic_source.medium`)

## Queries

| File | Purpose |
|---|---|
| [`01_dataset_overview.sql`](sql/01_dataset_overview.sql) | Events, users, days |
| [`02_events_by_type.sql`](sql/02_events_by_type.sql) | Event counts by event_name |
| [`03_events_per_month.sql`](sql/03_events_per_month.sql) | Monthly event volume |
| [`04_december_purchases.sql`](sql/04_december_purchases.sql) | December purchases (date filtering with `_TABLE_SUFFIX`) |
| [`05_top_pages_december.sql`](sql/05_top_pages_december.sql) | Top pages by views (`UNNEST(event_params)`) |
| [`06_purchases_by_medium.sql`](sql/06_purchases_by_medium.sql) | Purchase events by first-touch medium |
| [`07_conversion_by_medium.sql`](sql/07_conversion_by_medium.sql) | User conversion rate by medium |
| [`08_data_quality_multi_medium_users.sql`](sql/08_data_quality_multi_medium_users.sql) | Data-quality check on multi-medium users |
| [`09_user_funnel.sql`](sql/09_user_funnel.sql) | User-level funnel with step conversion rates |
| [`10_session_conversion_december.sql`](sql/10_session_conversion_december.sql) | Sessions and session conversion rate (session id from `event_params`) |
| [`11_cohort_retention.sql`](sql/11_cohort_retention.sql) | Monthly cohort retention (window functions: `MIN() OVER`, `FIRST_VALUE() OVER`) |
| [`12_cart_rate_by_product.sql`](sql/12_cart_rate_by_product.sql) | Add-to-cart rate by product (`UNNEST(items)`) |
| [`13_engagement_buyers_vs_nonbuyers.sql`](sql/13_engagement_buyers_vs_nonbuyers.sql) | Engagement time, buyers vs non-buyers (`MAX(CASE…)` flag, median with `APPROX_QUANTILES`) |
| [`14_session_funnel.sql`](sql/14_session_funnel.sql) | Strict within-session funnel (session flags + chained `COUNTIF`) |

## How to run
1. Open the [BigQuery console](https://console.cloud.google.com/bigquery). The free BigQuery sandbox works; no billing account is needed.
2. Open a new SQL query tab, paste any file from `sql/`, and run it. All queries read from the public dataset, so no setup is required.

## Next steps
- Referral sources that bring buyers (`traffic_source.source` where medium = referral), to prioritise partnerships (recommendation 3)
- Landing pages by traffic source with engagement time, to find where visitors leave within seconds (recommendation 8)
- An ordered session funnel using `event_timestamp`, to confirm steps happen in sequence within each visit
