# GA4 E-commerce Funnel & Channel Analysis (BigQuery SQL)

An analysis of Google Analytics 4 e-commerce data in BigQuery. It asks three things: which acquisition channels bring buyers, how efficiently each channel converts, and where users drop out of the purchase funnel.

**Tools:** BigQuery (GoogleSQL) · GA4 BigQuery export schema
**Data:** [`bigquery-public-data.ga4_obfuscated_sample_ecommerce`](https://developers.google.com/analytics/bigquery/web-ecommerce-demo-dataset). This is the Google Merchandise Store sample: obfuscated GA4 event export data from 1 Nov 2020 to 31 Jan 2021.
**Dashboard:** [Looker Studio report](https://datastudio.google.com/reporting/0603d888-a46e-41bf-9aa0-41953035d230): daily trend, user funnel and channel conversion

---

## Key findings

1. **About 4 in 5 product viewers never add to cart.** Only 20.5% of users who viewed a product added one to their cart. That makes it the largest leak in the funnel.
2. **More than half of checkout starters don't buy.** 45.5% of users who began checkout completed a purchase. Overall, 7.2% of product viewers became buyers.
3. **Volume ≠ efficiency.** Organic search brought the most buyers (1,323), but referral converted best among named channels: 1.85% vs 1.18% for organic, about 1.6× higher. Paid search (cpc) had the lowest conversion rate (0.98%).
4. **December was the peak month.** It accounted for 2,434 of 5,692 purchases (about 43%) in the 3-month window.
5. **Event counts overstate funnel leakage.** At event level, checkout → purchase looks like 14.7%. At user level it is 45.5%, because users repeat checkout events. The funnel should be measured on users.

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

## 4. Most viewed pages (December 2020)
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

1. **Fix the product page → cart step first.** It is the largest leak: 79.5% of product viewers never add to cart. Next analysis: add-to-cart rate by product (`view_item` → `add_to_cart` per item) to find the worst-performing product pages. Then test price and shipping visibility, reviews, and the add-to-cart button.
2. **Reduce checkout abandonment.** 54.5% of users who begin checkout don't purchase, and the Shopping Cart is the 2nd most viewed page. Event-level counts show drop-off at both the shipping and payment steps, so check for unexpected shipping costs and payment friction, and offer guest checkout. Abandoned-checkout emails can recover some of these users.
3. **Grow referral.** It has the best conversion among named channels (1.85%, about 1.6× organic). Next analysis: which referral sites (`traffic_source.source`) bring buyers, to prioritise partnerships.
4. **Review paid search (cpc).** It has the lowest conversion rate (0.98%) and only 2.9% of purchases. Check keyword intent and landing-page relevance. A full verdict needs cost data (ROAS/CPA), which this dataset does not include.
5. **Clean up attribution tracking.** 25% of purchases sit under placeholder mediums and 15.2% of users map to multiple first-touch mediums. In a real implementation, audit UTM tagging and channel definitions before using channel numbers for budget decisions.
6. **Plan around seasonality.** December produced about 43% of purchases in the period. Launch holiday campaigns and inventory planning early, and compare any December result against the December baseline, not against Nov/Jan.

---

## Data quality notes

- **Users with multiple first-touch mediums.** The per-medium user counts sum to 328,574, not the 270,154 total users. Checking this showed that **41,164 users (15.2%)** are associated with more than one medium ([`08_data_quality_multi_medium_users.sql`](sql/08_data_quality_multi_medium_users.sql)). This is not expected in clean GA4 data, and Google notes that the obfuscated sample has limited internal consistency. **Channel conversion rates are therefore directional, not exact.**
- **Placeholder values.** `(data deleted)`, `<Other>` and NULL appear because the dataset is obfuscated.
- **Self-checks used:** purchase events by medium sum to 5,692 (matches the total). Funnel steps decrease monotonically. Purchasers (4,419) are fewer than purchase events (5,692).

## Method notes

- **First-touch attribution.** `traffic_source` in the GA4 export is the user's first acquisition source. The channel analysis answers *"which channels acquire users who later buy?"*, not *"which session drove the purchase?"*.
- **Funnel definition.** A user counts at a step if they performed that event at least once in the period. This is not a strict ordered path within a single session.
- **Cost-aware querying.** Queries read only the needed columns, and they use `_TABLE_SUFFIX` to scan only the required daily tables. (`LIMIT` does not reduce bytes scanned in BigQuery.)

## SQL techniques used
`COUNT(DISTINCT …)` · conditional counting with `COUNT(DISTINCT CASE WHEN … THEN user_pseudo_id END)` · CTEs (`WITH`) · `SAFE_DIVIDE` · `PARSE_DATE` + `DATE_TRUNC` · wildcard tables with `_TABLE_SUFFIX` · nested data with `UNNEST(event_params)` · RECORD fields (`traffic_source.medium`)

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

## How to run
1. Open the [BigQuery console](https://console.cloud.google.com/bigquery). The free BigQuery sandbox works; no billing account is needed.
2. Open a new SQL query tab, paste any file from `sql/`, and run it. All queries read from the public dataset, so no setup is required.

## Next steps
- Session-level analysis (`ga_session_id` from `event_params`) for a within-session funnel
- Monthly cohort retention
