# Profile: crb_we_di_dev.raw.pas_policy

* Rows: 219 | Size: 4123 | Files: 1 | Figures: exact
* Grain: one row per policy (PAS policy record) | Primary key: policy_id (verified by pattern C: 0 duplicate keys, 0 null keys on the full table); `policy_number` also unique | Role: dimension
* Update cadence: batch reload (data operations CREATE OR REPLACE TABLE, WRITE; 2 data commits in the last 100 history entries), last data write 2026-12-20 14:42:47 (DESCRIBE HISTORY)
* Storage: delta; clustering: none; partitioning: none; declared constraints: none

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| policy_id | int | 0.0 | 219 | 1.0 | key |  |
| policy_number | string | 0.0 | 219 | 1.0 | key | alternate key |
| inception | date | 0.0 | 6 | 0.0274 | date | underwriting year source |
| expiration | date | 0.0 | 6 | 0.0274 | date |  |
| insured_name | string | 0.0 | 44 | 0.2009 | text | sensitive (values withheld); avg length 28.9 |
| client_name | string | 0.0 | 4 | 0.0183 | text | sensitive (values withheld); avg length 17.9 |
| risk_covered | string | 0.0 | 1 | 0.0046 | dimension | single value |
| hereto_share_pct | decimal(9,4) | 0.0 | 1 | 0.0046 | measure | single value |
| gross_premium | decimal(19,4) | 0.0 | 3 | 0.0137 | measure | loss ratio denominator candidate |
| currency_code | string | 0.0 | 1 | 0.0046 | dimension | single value |

## Value distributions

* `policy_id`: min 12021, max 500199
* `inception`: min 2021-01-01, max 2026-01-01; top: 2025-01-01 (44), 2023-01-01 (44), 2024-01-01 (44), 2022-01-01 (43), 2021-01-01 (42), 2026-01-01 (2)
* `expiration`: min 2021-12-31, max 2026-12-31; top: 2025-12-31 (44), 2023-12-31 (44), 2024-12-31 (44), 2022-12-31 (43), 2021-12-31 (42), 2026-12-31 (2)
* `risk_covered`: top: CARGO INTERNATIONAL (219)
* `hereto_share_pct`: min 100.0000, max 100.0000
* `gross_premium`: min 500000.0000, max 25000000.0000, avg 621004.5662, sum 136000000.0; top: 500000.0000 (214), 1000000.0000 (4), 25000000.0000 (1)
* `currency_code`: top: USD (219)

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| policy_id | referenced by crb_we_di_dev.published.claim_policy.pas_policy_id (unreferenced rate 0.0) | 0.0 | one_to_one (from the left) |
| policy_id | referenced by crb_we_di_dev.transform.stg__eclipse_loss.PASPolicyId (unreferenced rate 0.0457) | 0.0 | many_to_one (from the left) |

## Coded values

* `risk_covered`: CARGO INTERNATIONAL (219). meaning: not confirmed
* `currency_code`: USD (219). meaning: not confirmed

## Lineage

* upstream_tables: 0, downstream_tables: 4, entity types: 3, last_seen: 2026-12-20 18:32:43 (system.access.table_lineage, last 90 days; counts only)

## Usage

* queries_30d: 62, users_30d: 2, distinct query shapes: 50 (system.query.history, word-boundary rlike)
* Common join columns (>= 2 of 20 sampled shapes): currency_code, policy_id, policy_number
* Common filter columns (>= 2 of 20 sampled shapes): policy_number

## Data quality flags

* `gross_premium` is USD only and takes 3 values (500,000 on 214 policies); no net, earned or adjusted premium column.
* 10 policies are not referenced by `stg__eclipse_loss` (PASPolicyId) or, via `claim_policy`, by `loss_claims`; 2 policies incept 2026-01-01 (staging inception max is 2025-01-01).
* `hereto_share_pct` is 100 on every row; `risk_covered` single value `CARGO INTERNATIONAL` (no conveyance).

## Materialization signals

* hot_table (queries_30d 62, top 2 of 7)
* multi_join (loss ratio needs financial detail -> loss_claims -> claim_policy -> pas_policy)
* fan_out (premium read through claim or movement rows double counts: stg_eclipse_loss_to_pas_policy has up to 86 rows per policy)

Profiled by session 04 (wave d2), run 139442061082799, 2026-12-20. Read-only SQL; all figures exact (every table is under 10M rows).
