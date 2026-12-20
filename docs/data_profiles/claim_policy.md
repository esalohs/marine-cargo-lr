# Profile: crb_we_di_dev.published.claim_policy

* Rows: 219 | Size: n/a (materialized view) | Files: n/a (materialized view) | Figures: exact
* Grain: one row per claim policy, mapping to one PAS policy | Primary key: claim_policy_id (verified by pattern C: 0 duplicate keys, 0 null keys on the full table); `pas_policy_id` and `policy_number` also unique | Role: bridge
* Update cadence: pipeline-refreshed materialized view, last refresh 2026-12-20 14:43:49 (information_schema.tables last_altered; DESCRIBE HISTORY not available: EXPECT_TABLE_NOT_VIEW.NO_ALTERNATIVE)
* Storage: materialized view (DESCRIBE DETAIL not supported for materialized views); clustering: none; partitioning: none; declared constraints: none

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| claim_policy_id | bigint | 0.0 | 219 | 1.0 | key |  |
| claim_policy_key | string | 0.0 | 219 | 1.0 | text | sensitive (values withheld); avg length 36.0 |
| pas_policy_id | bigint | 0.0 | 219 | 1.0 | fk |  |
| policy_number | string | 0.0 | 219 | 1.0 | key | alternate key |
| placement_id | string | 0.0 | 44 | 0.2009 | dimension |  |
| policy_effective_date | date | 0.0 | 6 | 0.0274 | date |  |
| policy_expiration_date | date | 0.0 | 6 | 0.0274 | date |  |
| etl_updated_date | timestamp | 0.0 | 1 | 0.0046 | date | single value |

## Value distributions

* `claim_policy_id`: min 64067115496361951, max 9217009288842893499 (hash key)
* `pas_policy_id`: min 12021, max 500199
* `placement_id`: 44 distinct values; the 20 most frequent each have 5 rows
* `policy_effective_date`: min 2021-01-01, max 2026-01-01; top: 2025-01-01 (44), 2023-01-01 (44), 2024-01-01 (44), 2022-01-01 (43), 2021-01-01 (42), 2026-01-01 (2)
* `policy_expiration_date`: min 2021-12-31, max 2026-12-31; top: 2025-12-31 (44), 2023-12-31 (44), 2024-12-31 (44), 2022-12-31 (43), 2021-12-31 (42), 2026-12-31 (2)
* `etl_updated_date`: 2026-12-20 14:43:43 on all 219 rows

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| claim_policy_id | referenced by crb_we_di_dev.published.loss_claims.claim_policy_id (unreferenced rate 0.0457) | 0.0 | many_to_one (from the left) |
| pas_policy_id | crb_we_di_dev.raw.pas_policy.policy_id | 0.0 | one_to_one |
| policy_number | referenced by crb_we_di_dev.transform.stg__eclipse_loss.PolicyNumber (unreferenced rate 0.0457) | 0.0 | many_to_one (from the left) |

## Coded values

* none (no code-like columns)

## Lineage

* upstream_tables: 1, downstream_tables: 1, entity types: 3, last_seen: 2026-12-20 18:32:21 (system.access.table_lineage, last 90 days; counts only)

## Usage

* queries_30d: 49, users_30d: 2, distinct query shapes: 48 (system.query.history, word-boundary rlike)
* Common join columns (>= 2 of 20 sampled shapes): claim_policy_id, pas_policy_id
* Common filter columns (>= 2 of 20 sampled shapes): none

## Data quality flags

* 10 claim policies have no claim in `loss_claims`.
* `etl_updated_date` single value (one refresh).

## Materialization signals

* multi_join (bridge on the loss ratio path)

Profiled by session 04 (wave d2), run 139442061082799, 2026-12-20. Read-only SQL; all figures exact (every table is under 10M rows).
