# Profile: crb_we_di_dev.published.loss_claims

* Rows: 223 | Size: n/a (materialized view) | Files: n/a (materialized view) | Figures: exact
* Grain: one row per claim | Primary key: claim_id (verified by pattern C: 0 duplicate keys, 0 null keys on the full table); `loss_id`, `broker_claim_number`, `carrier_claim_number` also unique | Role: dimension
* Update cadence: pipeline-refreshed materialized view, last refresh 2026-12-20 14:43:57 (information_schema.tables last_altered; DESCRIBE HISTORY not available: EXPECT_TABLE_NOT_VIEW.NO_ALTERNATIVE)
* Storage: materialized view (DESCRIBE DETAIL not supported for materialized views); clustering: none; partitioning: none; declared constraints: none

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| claim_id | bigint | 0.0 | 223 | 1.0 | key |  |
| claim_key | string | 0.0 | 223 | 1.0 | text | sensitive (values withheld); avg length 25.0 |
| lob_id | bigint | 0.0 | 1 | 0.0045 | dimension | single value |
| loss_id | bigint | 0.0 | 223 | 1.0 | key | alternate key |
| claim_policy_id | bigint | 0.0 | 209 | 0.9372 | fk |  |
| risk_location_id | bigint | 0.0 | 2 | 0.009 | fk | conveyance/location candidate |
| client_party_id | bigint | 0.0 | 43 | 0.1928 | fk | control client_id |
| data_source_instance_id | int | 0.0 | 1 | 0.0045 | dimension | single value |
| claim_scope_code | string | 0.0 | 1 | 0.0045 | dimension | single value |
| carrier_claim_number | string | 0.0 | 223 | 1.0 | text | sensitive (values withheld); avg length 24.5 |
| broker_claim_number | string | 0.0 | 223 | 1.0 | key | join key to stg__eclipse_loss |
| claim_status_code | string | 0.0 | 2 | 0.009 | dimension |  |
| cause_of_loss_code | string | 0.0 | 1 | 0.0045 | dimension | single value |
| claimant_name | string | 1.0 | 0 | 0.0 | dimension | always null |
| coverage_type | string | 0.0 | 1 | 0.0045 | dimension | single value |
| description | string | 0.0 | 2 | 0.009 | text | sensitive (values withheld); avg length 32.0 |
| litigation_description | string | 1.0 | 0 | 0.0 | dimension | always null |
| error_details | string | 1.0 | 0 | 0.0 | dimension | always null |
| consistency_grade | string | 0.0 | 1 | 0.0045 | dimension | single value |
| is_inconsistent | boolean | 0.0 | 1 | 0.0045 | dimension | single value |
| is_litigation | boolean | 0.0 | 1 | 0.0045 | dimension | single value |
| accident_date | date | 0.0 | 5 | 0.0224 | date |  |
| close_date | date | 0.009 | 6 | 0.0269 | date |  |
| etl_updated_date | timestamp | 0.0 | 1 | 0.0045 | date | single value |

## Value distributions

* `lob_id`: 1 (223)
* `risk_location_id`: 2 values, 112 and 111 rows
* `client_party_id`: 43 distinct; top: 1 (16), 2 (6), then 5 rows each for the next 18 most frequent values
* `data_source_instance_id`: 50000 (223)
* `claim_scope_code`: MARINE_CARGO (223)
* `claim_status_code`: Closed (221), Open (2)
* `cause_of_loss_code`: CARGO_DAMAGE (223)
* `coverage_type`: Marine Cargo (223)
* `consistency_grade`: High (223); `is_inconsistent`: False (223); `is_litigation`: False (223)
* `accident_date`: min 2021-02-15, max 2025-02-15; top: 2025-02-15 (46), 2024-02-15 (46), 2023-02-15 (45), 2022-02-15 (43), 2021-02-15 (43)
* `close_date`: min 2021-05-15, max 2026-01-15; top: 2023-05-15 (45), 2025-05-15 (45), 2024-05-15 (44), 2021-05-15 (43), 2022-05-15 (43), null (2), 2026-01-15 (1)
* `etl_updated_date`: 2026-12-20 14:43:50 on all 223 rows

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| client_party_id | crb_we_di_dev.raw.client_party.party_id | 0.0 | many_to_one |
| claim_policy_id | crb_we_di_dev.published.claim_policy.claim_policy_id | 0.0 | many_to_one |
| claim_id | referenced by crb_we_di_dev.published.loss_claims_financial_detail.claim_id (unreferenced rate 0.0) | 0.0 | many_to_one (from the left) |
| broker_claim_number | referenced by crb_we_di_dev.transform.stg__eclipse_loss.BrokerClaimNumber (unreferenced rate 0.0) | 0.0 | many_to_one (from the left) |

## Coded values

* `claim_status_code`: Closed (221), Open (2). meaning: not confirmed beyond the label
* `coverage_type`: Marine Cargo (223). meaning: not confirmed
* `claim_scope_code`: MARINE_CARGO (223). meaning: not confirmed
* `cause_of_loss_code`: CARGO_DAMAGE (223). meaning: not confirmed
* `consistency_grade`: High (223). meaning: not confirmed
* Glossary term General Average lists `coverage_type` and `claim_scope_code`: both are single-valued, so neither identifies general average claims.

## Lineage

* upstream_tables: 4, downstream_tables: 1, entity types: 3, last_seen: 2026-12-20 18:33:18 (system.access.table_lineage, last 90 days; counts only)

## Usage

* queries_30d: 57, users_30d: 2, distinct query shapes: 57 (system.query.history, word-boundary rlike)
* Common join columns (>= 2 of 20 sampled shapes): broker_claim_number, claim_id, claim_policy_id
* Common filter columns (>= 2 of 20 sampled shapes): claim_id, description

## Data quality flags

* `claimant_name`, `litigation_description`, `error_details` always null.
* `close_date` null on 2 rows (the 2 `Open` claims).
* Single-valued: `claim_scope_code = MARINE_CARGO`, `coverage_type = Marine Cargo`, `cause_of_loss_code = CARGO_DAMAGE`; no general average or conveyance code.
* `risk_location_id` has 2 values that align with `stg__eclipse_loss.LocationName` (111 and 112 claims, 1 claim has movements at both locations).

## Materialization signals

* hot_table (queries_30d 57, top 2 of 7)
* multi_join (on the loss ratio path)

Profiled by session 04 (wave d2), run 139442061082799, 2026-12-20. Read-only SQL; all figures exact (every table is under 10M rows).
