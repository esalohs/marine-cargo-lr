# Profile: crb_we_marine_uat.dev_ethan_lee_published.policy_loss_ratio

* Rows: 219 | Type: materialized view (Lakeflow Spark Declarative Pipeline `marine_cargo_lr_pipeline`) | Figures: exact
* Grain: one row per policy | Primary key: `policy_id` (verified by pattern C: 0 duplicate keys; `policy_number` also unique) | Role: fact (policy-grain premium and claims) / dimension for policy
* Loss ratio = sum(incurred_usd) / sum(gross_premium_usd), computed at query time (not stored).
* Update cadence: triggered pipeline refresh; last refresh 2026-12-20 23:19 UTC (pipeline event log). `DESCRIBE HISTORY` does not apply to materialized views.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| policy_id | int | 0.0 | 219 | 1.0 | key | PAS policy identifier |
| policy_number | string | 0.0 | 219 | 1.0 | dimension | Policy reference |
| underwriting_year | int | 0.0 | 6 | 0.0274 | dimension | year(inception) |
| client_party_id | bigint | 0.0457 | 43 | 0.1963 | fk | Null on the 10 policies without claims |
| client_name | string | 0.0457 | 43 | 0.1963 | dimension | sensitive (values withheld); avg length 29.3 |
| inception | date | 0.0 | 6 | 0.0274 | date | Policy inception |
| expiration | date | 0.0 | 6 | 0.0274 | date | Inclusive expiry |
| gross_premium_usd | decimal(19,4) | 0.0 | 3 | 0.0137 | measure | Written gross premium, USD |
| incurred_usd | decimal(38,10) | 0.0 | 209 | 0.9543 | measure | Gross incurred of the policy's claims, USD |
| net_incurred_usd | decimal(38,9) | 0.0 | 209 | 0.9543 | measure | Net of recoveries, USD |
| general_average_incurred_usd | decimal(38,9) | 0.0 | 2 | 0.0091 | measure | General average part, USD |
| claim_count | bigint | 0.0 | 5 | 0.0228 | measure | Claims on the policy |

## Value distributions
* underwriting_year: 2021 42, 2022 43, 2023 44, 2024 44, 2025 44, 2026 2.
* inception: 1 January of each year 2021-2026; expiration: 31 December of the same year (annual policies).
* gross_premium_usd: 500,000 on 214 policies, 1,000,000 on 4, 25,000,000 on 1; sum 136,000,000; avg 621,004.57.
* incurred_usd: min 0, max 20,431,374.50, sum 25,233,969.99 (equals the claim tables). net_incurred_usd equals incurred_usd.
* general_average_incurred_usd: 0 on 218 policies, 91,000 on 1.
* claim_count: 0 on 10, 1 on 201, 2 on 3, 3 on 4, 4 on 1; sum 223.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| (right side) policy_id | from claim_financials, claim_interest_financials | 0.0 | many_to_one |
| client_party_id, underwriting_year | claims_by_client_year_currency | 0.0457 | many_to_many (do not join) |

Unreferenced rate (pattern D2) from the claim tables: 10 of 219 policies (0.0457) have no claim rows.

## Coded values
No code-like columns besides underwriting_year (above).

## Lineage
upstream_tables 4, downstream_tables 0, entity_types 1, last_seen 2026-12-20 (90 days; counts only).

## Usage
queries_30d 2, users_30d 1. Common join/filter columns: skipped (usage sample not diverse: 1 distinct query shapes).

## Data quality flags
* 10 policies (4.57%) have no claims and a null client_party_id / client_name: a loss ratio by client excludes their premium unless null client is kept as its own group.
* One policy has 25,000,000 premium (18% of total premium) vs a typical 500,000; it dominates loss ratios at its grain.
* Underwriting year 2026 has 2 policies and no claims (premium 1,000,000 in total per the pipeline design).
* Premium is written gross premium in USD only; no earned/adjusted premium and no native-currency premium, so loss ratio is USD only.
* net_incurred_usd = incurred_usd (recoveries are 0).

## Materialization signals
* `hot_table` (tie rule; see data_model_summary.md).
* Policy-grain table: the correct source for premium; reading premium through a claim-table join fans out.
