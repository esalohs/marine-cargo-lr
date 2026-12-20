# Profile: crb_we_marine_uat.dev_ethan_lee_published.claims_by_client_year_currency

* Rows: 220 | Type: materialized view (Lakeflow Spark Declarative Pipeline `marine_cargo_lr_pipeline`) | Figures: exact
* Grain: one row per client, underwriting year and currency | Primary key: (`client_party_id`, `underwriting_year`, `currency_code`) (verified by pattern C: 0 duplicate keys) | Role: fact (aggregate of claim_financials)
* Reconciles to the authoritative control `client_incurred_claims` (same keys; see docs/reconciliation/).
* Update cadence: triggered pipeline refresh; last refresh 2026-12-20 23:19 UTC (pipeline event log). `DESCRIBE HISTORY` does not apply to materialized views.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| client_party_id | bigint | 0.0 | 43 | 0.1955 | key | Insured party |
| client_name | string | 0.0 | 43 | 0.1955 | dimension | sensitive (values withheld); avg length 28.5 |
| underwriting_year | int | 0.0 | 5 | 0.0227 | key | year(policy inception) |
| currency_code | string | 0.0 | 3 | 0.0136 | key | Original currency |
| incurred | decimal(28,2) | 0.0 | 220 | 1.0 | measure | Native |
| paid | decimal(28,2) | 0.0 | 220 | 1.0 | measure | Native |
| outstanding | decimal(28,2) | 0.0 | 3 | 0.0136 | measure | Native |
| recovered | decimal(28,2) | 0.0 | 1 | 0.0045 | measure | Native (always 0) |
| net_incurred | decimal(29,2) | 0.0 | 220 | 1.0 | measure | Native |
| incurred_usd | decimal(38,10) | 0.0 | 220 | 1.0 | measure | USD |
| paid_usd | decimal(38,10) | 0.0 | 220 | 1.0 | measure | USD |
| outstanding_usd | decimal(38,10) | 0.0 | 3 | 0.0136 | measure | USD |
| recovered_usd | decimal(38,10) | 0.0 | 1 | 0.0045 | measure | USD (always 0) |
| net_incurred_usd | decimal(38,9) | 0.0 | 220 | 1.0 | measure | USD |
| claim_count | bigint | 0.0 | 2 | 0.0091 | measure | Distinct claims in the group |

## Value distributions
* underwriting_year: 2021 43, 2022 43, 2023 44, 2024 45, 2025 45.
* incurred: min 0.00, max 20,110,150.00, sum 24,668,994.00; paid sum 24,598,994.00; outstanding 0 on 218 rows, sum 70,000.00 (native, mixed currencies).
* incurred_usd sum 25,233,969.99; paid_usd 25,158,569.99; outstanding_usd 75,400.00.
* claim_count: 1 on 216 rows, 2 on 4 rows; sum 224.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| (right side) client_party_id, underwriting_year, currency_code | from claim_financials, claim_interest_financials | 0.0 | many_to_one |
| (right side) client_party_id, underwriting_year | from policy_loss_ratio | 0.0457 | many_to_many (do not join; no currency on the policy side) |

Every key is referenced by claim_financials (unreferenced rate 0.0).

## Coded values
* currency_code: `USD` 80, `GBP` 77, `EUR` 63.

## Lineage
upstream_tables 1, downstream_tables 0, entity_types 1, last_seen 2026-12-20 (90 days; counts only).

## Usage
queries_30d 2, users_30d 1. Common join/filter columns: skipped (usage sample not diverse: 1 distinct query shapes).

## Data quality flags
* `claim_count` sums to 224 against 223 distinct claims: a claim with amounts in 2 currencies is counted once per currency. Do not sum claim_count across currencies; count distinct claim_id from claim_financials instead.
* recovered is always 0.
* Native amounts: aggregate only within currency_code.

## Materialization signals
* `hot_table` (tie rule; see data_model_summary.md). Already an aggregate; no further materialization suggested.
