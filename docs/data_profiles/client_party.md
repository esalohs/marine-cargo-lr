# Profile: crb_we_di_dev.raw.client_party

* Rows: 48 | Size: 1988 | Files: 1 | Figures: exact
* Grain: one row per client or broker-office party | Primary key: party_id (verified by pattern C: 0 duplicate keys, 0 null keys on the full table) | Role: dimension
* Update cadence: batch reload (data operations CREATE OR REPLACE TABLE, WRITE; 2 data commits in the last 100 history entries), last data write 2026-12-20 14:42:57 (DESCRIBE HISTORY)
* Storage: delta; clustering: none; partitioning: none; declared constraints: none

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| party_id | bigint | 0.0 | 48 | 1.0 | key |  |
| global_party_id | bigint | 0.0 | 47 | 0.9792 | fk | not unique (1001 on 2 rows) |
| party_name | string | 0.0 | 48 | 1.0 | text | sensitive (values withheld); avg length 28.1 |
| is_broker_office | boolean | 0.0 | 2 | 0.0417 | dimension |  |

## Value distributions

* `party_id`: min 1, max 9003, avg 2247.8542, sum 107897.0
* `global_party_id`: min 1001, max 9003, avg 2349.9375; 47 distinct values over 48 rows, value 1001 on 2 rows, every other value on 1 row
* `is_broker_office`: top: False (45), True (3)

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| party_id | referenced by crb_we_di_dev.published.loss_claims.client_party_id (unreferenced rate 0.1042) | 0.0 | many_to_one (from the left) |
| global_party_id | referenced by crb_we_di_dev.transform.stg__eclipse_loss.GlobalClientId (unreferenced rate 0.0851) | 0.0 | many_to_many (from the left; join marked failed) |

## Coded values

* `is_broker_office`: False (45), True (3). meaning: not confirmed beyond the column name

## Lineage

* upstream_tables: 0, downstream_tables: 1, entity types: 3, last_seen: 2026-12-20 18:34:02 (system.access.table_lineage, last 90 days; counts only)

## Usage

* queries_30d: 11, users_30d: 2, distinct query shapes: 10 (system.query.history, word-boundary rlike)
* Common join columns (>= 2 of 10 sampled shapes): party_id
* Common filter columns (>= 2 of 10 sampled shapes): is_broker_office

## Data quality flags

* `global_party_id` is not unique: value 1001 occurs on 2 parties, so joins on it fan out (use `party_id`).
* 3 of 48 parties are broker offices (`is_broker_office = true`); 5 parties are not referenced by any claim.

## Materialization signals

* filter_columns: is_broker_office

Profiled by session 04 (wave d2), run 139442061082799, 2026-12-20. Read-only SQL; all figures exact (every table is under 10M rows).
