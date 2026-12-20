# Profile: crb_we_marine_uat.dev_ethan_lee_published.claim_interest_financials

* Rows: 670 | Type: materialized view (Lakeflow Spark Declarative Pipeline `marine_cargo_lr_pipeline`) | Figures: exact
* Grain: one row per claim, currency and interest | Primary key: (`claim_id`, `currency_code`, `interest`) (verified by pattern C: 0 duplicate keys) | Role: fact
* Every claim-currency pair has a row for each of the 3 interests, including zero-amount rows (224 rows have incurred = 0).
* Update cadence: triggered pipeline refresh; last refresh 2026-12-20 23:19 UTC (pipeline event log). `DESCRIBE HISTORY` does not apply to materialized views.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| claim_id | bigint | 0.0 | 223 | 0.3328 | key, fk | Claim surrogate |
| broker_claim_number | string | 0.0 | 223 | 0.3328 | dimension | Long broker claim reference |
| client_party_id | bigint | 0.0 | 43 | 0.0642 | fk | Insured party |
| client_name | string | 0.0 | 43 | 0.0642 | dimension | sensitive (values withheld); avg length 28.3 |
| policy_id | int | 0.0 | 209 | 0.3119 | fk | PAS policy identifier |
| policy_number | string | 0.0 | 209 | 0.3119 | dimension | Policy reference |
| underwriting_year | int | 0.0 | 5 | 0.0075 | dimension | year(policy inception) |
| currency_code | string | 0.0 | 3 | 0.0045 | key, dimension | Original currency |
| interest | string | 0.0 | 3 | 0.0045 | key, dimension | cargo, expenses, general average |
| is_general_average | boolean | 0.0 | 2 | 0.003 | dimension | interest = 'general average' |
| paid_indemnity | decimal(38,4) | 0.0 | 220 | 0.3284 | measure | Native |
| paid_fees | decimal(38,4) | 0.0 | 46 | 0.0687 | measure | Native |
| outstanding | decimal(30,4) | 0.0 | 4 | 0.006 | measure | Native |
| incurred | decimal(38,4) | 0.0 | 266 | 0.397 | measure | paid_indemnity + paid_fees + outstanding, native |
| paid_indemnity_usd | decimal(38,11) | 0.0 | 223 | 0.3328 | measure | USD |
| paid_fees_usd | decimal(38,11) | 0.0 | 109 | 0.1627 | measure | USD |
| outstanding_usd | decimal(38,10) | 0.0 | 5 | 0.0075 | measure | USD |
| incurred_usd | decimal(38,9) | 0.0 | 332 | 0.4955 | measure | USD |

## Value distributions
* underwriting_year: 2021 132, 2022 129, 2023 134, 2024 137, 2025 138.
* paid_indemnity: min 0, max 20,000,000.00, sum 24,479,709.00 (native). paid_fees: max 10,000.00, sum 119,285.00. outstanding: 0 on 666 rows, sum 70,000.00. incurred: max 20,000,000.00, sum 24,668,994.00 (native, mixed currencies).
* USD sums: paid_indemnity_usd 25,025,733.24; paid_fees_usd 132,836.75; outstanding_usd 75,400.00; incurred_usd 25,233,969.99 (equals claim_financials.incurred_usd total).
* General average (is_general_average): incurred_usd sum 91,000.00, from 1 claim with non-zero amounts.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| policy_id | policy_loss_ratio.policy_id | 0.0 | many_to_one |
| client_party_id, underwriting_year, currency_code | claims_by_client_year_currency (same keys) | 0.0 | many_to_one |
| claim_id, currency_code | claim_financials (claim_id, currency_code) | 0.0 | many_to_many (do not join; right side has up to 2 participations per key) |

Attributes agree with `policy_loss_ratio` on every matched row (0 differences in underwriting_year or client_party_id).

## Coded values
* interest: `expenses` 224 (33.43%), `cargo` 223 (33.28%), `general average` 223 (33.28%). Meaning: Eclipse movement interest (cargo indemnity, expenses, general average contribution), from the pipeline design.
* is_general_average: true 223, false 447 (true on every `general average` row, including zero-amount rows).
* currency_code: `USD` 250, `GBP` 231, `EUR` 189.

## Lineage
upstream_tables 3, downstream_tables 1, entity_types 1, last_seen 2026-12-20 (90 days; counts only).

## Usage
queries_30d 2, users_30d 1. Common join/filter columns: skipped (usage sample not diverse: 1 distinct query shapes).

## Data quality flags
* Counting general average claims with `is_general_average` alone gives 223 (every claim has a zero GA row); count GA claims with `is_general_average AND incurred <> 0` (1 claim today).
* 224 zero-amount rows (placeholder interest rows).
* `expenses` has 224 rows vs 223 for the other interests (one claim-currency has an expenses row only).

## Materialization signals
* `hot_table` (tie rule; see data_model_summary.md).
* `fan_out` risk if premium is read through the join to `policy_loss_ratio`.
