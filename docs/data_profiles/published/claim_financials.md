# Profile: crb_we_marine_uat.dev_ethan_lee_published.claim_financials

* Rows: 447 | Type: materialized view (Lakeflow Spark Declarative Pipeline `marine_cargo_lr_pipeline`) | Figures: exact
* Grain: one row per current claim participation (claim + participation + currency) | Primary key: `loss_claims_financial_detail_id` (verified by pattern C: 0 duplicate keys) | Role: fact
* Not unique: (`claim_id`, `currency_code`) has duplicates (a claim can have 2 participations in one currency).
* Update cadence: triggered pipeline refresh; last refresh 2026-12-20 23:19 UTC (pipeline event log, 2 completed updates, both 2026-12-20). `DESCRIBE HISTORY` does not apply to materialized views.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| loss_claims_financial_detail_id | bigint | 0.0 | 447 | 1.0 | key | Stable surrogate for claim + participation + currency |
| claim_id | bigint | 0.0 | 223 | 0.4989 | fk | Claim surrogate |
| broker_claim_number | string | 0.0 | 223 | 0.4989 | dimension | Long broker claim reference; 1:1 with claim_id |
| claim_status_code | string | 0.0 | 2 | 0.0045 | dimension | Latest Open/Closed status |
| client_party_id | bigint | 0.0 | 43 | 0.0962 | fk | Insured party; never a broker office |
| client_name | string | 0.0 | 43 | 0.0962 | dimension | sensitive (values withheld); avg length 28.3 |
| policy_id | int | 0.0 | 209 | 0.4676 | fk | PAS policy identifier |
| policy_number | string | 0.0 | 209 | 0.4676 | dimension | Policy reference; 1:1 with policy_id |
| underwriting_year | int | 0.0 | 5 | 0.0112 | dimension | year(policy inception) |
| currency_code | string | 0.0 | 3 | 0.0067 | dimension | Original (native) currency |
| loss_location_type | string | 0.0 | 2 | 0.0045 | dimension | Transit route vs storage location (only conveyance-like attribute in the published layer) |
| has_general_average | boolean | 0.0 | 2 | 0.0045 | dimension | Claim has non-zero general average amounts |
| valued_as_of | date | 0.0 | 1 | 0.0022 | date | Valuation date |
| fx_rate_type | string | 0.0 | 1 | 0.0022 | dimension | FX rate type used for *_usd |
| fx_rate_date | date | 0.0 | 1 | 0.0022 | date | Effective date of the FX rate used |
| fx_rate_to_usd | decimal(19,8) | 0.0 | 3 | 0.0067 | measure (rate, not additive) | One rate per currency |
| incurred | decimal(18,2) | 0.0 | 447 | 1.0 | measure | Gross incurred, native |
| paid | decimal(18,2) | 0.0 | 447 | 1.0 | measure | Paid, native |
| outstanding | decimal(18,2) | 0.0 | 5 | 0.0112 | measure | Outstanding, native |
| recovered | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | Recoveries, native (always 0 today) |
| net_incurred | decimal(19,2) | 0.0 | 447 | 1.0 | measure | incurred - recovered, native |
| incurred_usd | decimal(38,10) | 0.0 | 447 | 1.0 | measure | USD |
| paid_usd | decimal(38,10) | 0.0 | 447 | 1.0 | measure | USD |
| outstanding_usd | decimal(38,10) | 0.0 | 5 | 0.0112 | measure | USD |
| recovered_usd | decimal(38,10) | 0.0 | 1 | 0.0022 | measure | USD (always 0 today) |
| net_incurred_usd | decimal(38,9) | 0.0 | 447 | 1.0 | measure | USD |

## Value distributions
* underwriting_year: 2021 88, 2022 86, 2023 90, 2024 91, 2025 92 (min 2021, max 2025).
* valued_as_of: 2026-12-20 on all rows; fx_rate_date: 2026-11-30 on all rows; fx_rate_type: ECLIPSE on all rows.
* fx_rate_to_usd: 1.00 (167 rows), 1.27 (154), 1.09 (126).
* incurred: min 0.00, max 12,006,000.00, avg 55,187.91, sum 24,668,994.00 (native, mixed currencies; do not add across currencies).
* paid: min 0.00, max 12,006,000.00, sum 24,598,994.00 (native).
* outstanding: 0.00 on 443 rows; 4 rows non-zero (max 30,000.00); sum 70,000.00 (native).
* recovered / recovered_usd: 0 on all rows.
* incurred_usd: min 0, max 12,006,000.00, avg 56,451.83, sum 25,233,969.99. paid_usd sum 25,158,569.99. outstanding_usd sum 75,400.00. net_incurred_usd sum 25,233,969.99.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| policy_id | policy_loss_ratio.policy_id | 0.0 | many_to_one |
| client_party_id, underwriting_year, currency_code | claims_by_client_year_currency (same keys) | 0.0 | many_to_one |
| claim_id, currency_code | from claim_interest_financials (same keys) | 0.0 | many_to_many (do not join) |

Attributes agree with `policy_loss_ratio` on every matched row (0 rows where underwriting_year, client_party_id or policy_number differ).

## Coded values
* claim_status_code: `Closed` 443 (99.11%), `Open` 4 (0.89%). Meaning: as named (column comment).
* currency_code: `USD` 167 (37.36%), `GBP` 154 (34.45%), `EUR` 126 (28.19%). ISO 4217.
* loss_location_type: `transit route` 226 (50.56%), `storage location` 221 (49.44%). Meaning: whether the loss location is a transit route or a storage location (meaning from the values; mapping to vessel/voyage conveyance not confirmed).
* has_general_average: false 445, true 2 (1 claim, 2 participation rows).
* fx_rate_type: `ECLIPSE` 447.

## Lineage
upstream_tables 4, downstream_tables 2, entity_types 1, last_seen 2026-12-20 (system.access.table_lineage, 90 days; counts only).

## Usage
queries_30d 2, users_30d 1. Common join/filter columns: skipped (usage sample not diverse: 1 distinct query shapes).

## Data quality flags
* `recovered` is 0 on every row, so net = gross today.
* No `conveyance` column (vessel/voyage) in the published layer; `loss_location_type` is the only conveyance-like attribute.
* Native amounts are in 3 currencies; sum native measures only grouped by `currency_code`.
* Rows with incurred = 0 exist (min 0.00).

## Materialization signals
* `hot_table` (all 4 published tables tie at 2 queries in 30 days; the tie rule includes all; usage is pipeline and test traffic only).
* `fan_out` risk if premium is read through the join to `policy_loss_ratio` (many claim rows per policy).
