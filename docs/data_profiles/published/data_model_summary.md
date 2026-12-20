# Data Model Summary — marine_cargo_loss_ratio (published tables)

Session 28 (wave d7), run 1048389536213420, 2026-12-20. Profiles of the 4 published tables in `crb_we_marine_uat.dev_ethan_lee_published` (the `source_schemas` of `sdk_config.json`), written by pipeline update 22abb83c-1a6c-4df6-adb1-67b2b43dd1cb. Pipeline-internal objects in the schema (`__materialization_mat_*` backing tables, `event_log_*`) are not published tables and are not profiled. All figures exact (every table < 10M rows). Read-only SQL.

## Tables
| table | rows | grain | primary_key | role | profile |
|---|---|---|---|---|---|
| crb_we_marine_uat.dev_ethan_lee_published.claim_financials | 447 | one row per current claim participation | loss_claims_financial_detail_id | fact | [claim_financials](claim_financials.md) |
| crb_we_marine_uat.dev_ethan_lee_published.claim_interest_financials | 670 | one row per claim, currency and interest | claim_id, currency_code, interest | fact | [claim_interest_financials](claim_interest_financials.md) |
| crb_we_marine_uat.dev_ethan_lee_published.claims_by_client_year_currency | 220 | one row per client, underwriting year and currency | client_party_id, underwriting_year, currency_code | fact (aggregate) | [claims_by_client_year_currency](claims_by_client_year_currency.md) |
| crb_we_marine_uat.dev_ethan_lee_published.policy_loss_ratio | 219 | one row per policy | policy_id | fact (premium) / policy dimension | [policy_loss_ratio](policy_loss_ratio.md) |

## Entity-relationship diagram
```mermaid
erDiagram
  POLICY_LOSS_RATIO ||--o{ CLAIM_FINANCIALS : "policy_id = policy_id"
  POLICY_LOSS_RATIO ||--o{ CLAIM_INTEREST_FINANCIALS : "policy_id = policy_id"
  CLAIMS_BY_CLIENT_YEAR_CURRENCY ||--|{ CLAIM_FINANCIALS : "client_party_id, underwriting_year, currency_code"
  CLAIMS_BY_CLIENT_YEAR_CURRENCY ||--|{ CLAIM_INTEREST_FINANCIALS : "client_party_id, underwriting_year, currency_code"
  CLAIM_FINANCIALS }o--o{ CLAIM_INTEREST_FINANCIALS : "claim_id, currency_code (many_to_many, do not join)"
```

## Joins
| left | right | keys | verified_cardinality | orphan_rate | query_used |
|---|---|---|---|---|---|
| crb_we_marine_uat.dev_ethan_lee_published.claim_financials | crb_we_marine_uat.dev_ethan_lee_published.policy_loss_ratio | policy_id = policy_id | many_to_one | 0.0 | WITH l AS (SELECT policy_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published.claim_financials GROUP BY policy_id), r AS (SELECT policy_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published.policy_loss_ratio GROUP BY policy_id) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |
| crb_we_marine_uat.dev_ethan_lee_published.claim_interest_financials | crb_we_marine_uat.dev_ethan_lee_published.policy_loss_ratio | policy_id = policy_id | many_to_one | 0.0 | WITH l AS (SELECT policy_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published.claim_interest_financials GROUP BY policy_id), r AS (SELECT policy_id AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published.policy_loss_ratio GROUP BY policy_id) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |
| crb_we_marine_uat.dev_ethan_lee_published.claim_financials | crb_we_marine_uat.dev_ethan_lee_published.claims_by_client_year_currency | client_party_id = client_party_id, underwriting_year = underwriting_year, currency_code = currency_code | many_to_one | 0.0 | WITH l AS (SELECT struct(client_party_id, underwriting_year, currency_code) AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published.claim_financials GROUP BY client_party_id, underwriting_year, currency_code), r AS (SELECT struct(client_party_id, underwriting_year, currency_code) AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published.claims_by_client_year_currency GROUP BY client_party_id, underwriting_year, currency_code) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |
| crb_we_marine_uat.dev_ethan_lee_published.claim_interest_financials | crb_we_marine_uat.dev_ethan_lee_published.claims_by_client_year_currency | client_party_id = client_party_id, underwriting_year = underwriting_year, currency_code = currency_code | many_to_one | 0.0 | WITH l AS (SELECT struct(client_party_id, underwriting_year, currency_code) AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published.claim_interest_financials GROUP BY client_party_id, underwriting_year, currency_code), r AS (SELECT struct(client_party_id, underwriting_year, currency_code) AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published.claims_by_client_year_currency GROUP BY client_party_id, underwriting_year, currency_code) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |
| crb_we_marine_uat.dev_ethan_lee_published.claim_interest_financials | crb_we_marine_uat.dev_ethan_lee_published.claim_financials | claim_id = claim_id, currency_code = currency_code | many_to_many | 0.0 | WITH l AS (SELECT struct(claim_id, currency_code) AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published.claim_interest_financials GROUP BY claim_id, currency_code), r AS (SELECT struct(claim_id, currency_code) AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published.claim_financials GROUP BY claim_id, currency_code) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |
| crb_we_marine_uat.dev_ethan_lee_published.policy_loss_ratio | crb_we_marine_uat.dev_ethan_lee_published.claims_by_client_year_currency | client_party_id = client_party_id, underwriting_year = underwriting_year | many_to_many | 0.0457 | WITH l AS (SELECT struct(client_party_id, underwriting_year) AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published.policy_loss_ratio GROUP BY client_party_id, underwriting_year), r AS (SELECT struct(client_party_id, underwriting_year) AS k, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published.claims_by_client_year_currency GROUP BY client_party_id, underwriting_year) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k = r.k |

Pattern G results (max_left / max_right / matched_keys): 8 / 1 / 209; 12 / 1 / 209; 4 / 1 / 220; 6 / 1 / 220; 3 / 2 / 224; 1 / 3 / 209.

Orphans (pattern D, left rows with no right key) and unreferenced right keys (pattern D2):

| join | left_rows | orphan_rows | right_keys | unreferenced_keys | unreferenced_rate |
|---|---|---|---|---|---|
| claim_financials -> policy_loss_ratio | 447 | 0 | 219 | 10 | 0.0457 |
| claim_interest_financials -> policy_loss_ratio | 670 | 0 | 219 | 10 | 0.0457 |
| claim_financials -> claims_by_client_year_currency | 447 | 0 | 220 | 0 | 0.0 |
| claim_interest_financials -> claims_by_client_year_currency | 670 | 0 | 220 | 0 | 0.0 |
| claim_interest_financials -> claim_financials | 670 | 0 | 224 | 0 | 0.0 |
| policy_loss_ratio -> claims_by_client_year_currency | 219 | 10 (null client_party_id) | 209 | 0 | 0.0 |

Consistency: on the policy_id joins, `underwriting_year`, `client_party_id` and `policy_number` agree on every matched row (0 differences). `incurred_usd` totals agree across all 4 tables (25,233,969.99); general average incurred_usd agrees between `policy_loss_ratio` and `claim_interest_financials` (91,000.00).

Use only the 4 many_to_one joins. The 2 many_to_many joins are recorded so synthesis does not add them.

## Materialization candidates
| table_or_join | signals | suggested dimensions | note |
|---|---|---|---|
| all 4 published tables | hot_table | none | Every table has 2 queries in 30 days (pipeline and test traffic, 1 user); the tie rule flags all 4. Not a real usage signal; no materialization needed at these sizes (< 1,000 rows). |
| claim_financials -> policy_loss_ratio | fan_out | underwriting_year, client_party_id | Premium read through this join is repeated per claim row (up to 8 rows per policy). Take premium from policy_loss_ratio at policy grain. |
| claim_interest_financials -> policy_loss_ratio | fan_out | underwriting_year, is_general_average | Same as above (up to 12 rows per policy). |
| claim_interest_financials -> claim_financials, policy_loss_ratio -> claims_by_client_year_currency | fan_out (many_to_many) | none | Do not join. |

No `large_table` (largest table 670 rows). `multi_join`: the loss ratio KPI is answerable from `policy_loss_ratio` alone, so not flagged.

## Data quality flags
| table | column | issue | impact on metric views |
|---|---|---|---|
| all | recovered, recovered_usd, net_incurred* | recoveries are 0 on every row | net equals gross today; keep both measures |
| claim_financials, claim_interest_financials, claims_by_client_year_currency | native amounts | 3 currencies (USD, GBP, EUR) | native measures only meaningful grouped by currency_code; cross-currency totals use *_usd |
| claim_interest_financials | is_general_average | true on 223 rows (a zero-amount GA row per claim); 1 claim with non-zero GA (91,000 USD) | count GA claims with a non-zero amount filter |
| claim_interest_financials | incurred | 224 zero-amount rows | counts of rows are not counts of claims |
| claims_by_client_year_currency | claim_count | sums to 224 vs 223 distinct claims (one claim in 2 currencies) | do not sum claim_count across currencies |
| policy_loss_ratio | client_party_id, client_name | null on 10 policies (no claims) | premium of these policies drops out of client-level loss ratios unless the null group is kept |
| policy_loss_ratio | gross_premium_usd | one policy 25,000,000 (18% of 136,000,000 total); written premium only, USD only | loss ratio in USD on written premium; no earned or adjusted premium |
| policy_loss_ratio | underwriting_year | 2026 has 2 policies and no claims | 2026 loss ratio is 0 |
| all | (conveyance) | no vessel/voyage conveyance column; `loss_location_type` (transit route / storage location) on claim_financials is the only conveyance-like attribute | the request's "by conveyance" can only use loss_location_type; flag to session 05 |
| all | client_name | sensitive (values withheld) | expose as dimension but no sample values in docs |

## Not available
* `DESCRIBE HISTORY`: not applicable to materialized views; update cadence taken from the pipeline event log (2 completed updates, last 2026-12-20 23:19 UTC).
* `system.access.table_lineage` and `system.query.history` were available (counts only reported).
* Common join/filter columns: skipped for every table (usage sample not diverse: 1 distinct query shape).
