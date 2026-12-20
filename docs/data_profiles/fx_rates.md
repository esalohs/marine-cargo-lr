# Profile: crb_we_di_dev.raw.fx_rates

* Rows: 30,312 | Size: 26564 | Files: 8 | Figures: exact
* Grain: one row per currency, rate type and effective date | Primary key: currency_code, rate_type, effective_date (verified by pattern C: 0 duplicate keys, 0 null keys on the full table) | Role: reference
* Update cadence: batch reload (data operations CREATE OR REPLACE TABLE, WRITE; 2 data commits in the last 100 history entries), last data write 2026-12-20 14:42:52 (DESCRIBE HISTORY)
* Storage: delta; clustering: none; partitioning: none; declared constraints: none

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| currency_code | string | 0.0 | 3 | 0.0001 | key |  |
| rate_type | string | 0.0 | 4 | 0.0001 | key |  |
| effective_date | date | 0.0 | 2526 | 0.0833 | key |  |
| rate_to_usd | decimal(19,8) | 0.0 | 9 | 0.0003 | measure |  |

## Value distributions

* `currency_code`: top: USD (10104), GBP (10104), EUR (10104)
* `rate_type`: top: ECLIPSE (7578), CLOSE (7578), CRRNT (7578), AVG (7578)
* `effective_date`: min 2020-01-01, max 2026-11-30
* `rate_to_usd`: min 1.00000000, max 1.27254000, avg 1.1202; top: 1.00000000 (10104), 1.08782000 (2526), 1.09000000 (2526), 1.09218000 (2526), 1.27000000 (2526), 1.26746000 (2526), 1.09109000 (2526), 1.27254000 (2526), 1.27127000 (2526)
* Rate per type (measured: 1 distinct rate per currency and rate type): ECLIPSE EUR 1.09, GBP 1.27; CLOSE EUR 1.09109, GBP 1.27127; CRRNT EUR 1.09218, GBP 1.27254; AVG EUR 1.08782, GBP 1.26746; USD 1.0 for every type

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| currency_code, effective_date (rate_type = 'ECLIPSE') | referenced by crb_we_di_dev.published.loss_claims_financial_detail.currency_code, valued_as_of (as-of) (unreferenced rate 0.9996) | 0.0 | many_to_one (from the left) |
| currency_code, effective_date (rate_type = 'ECLIPSE') | referenced by crb_we_di_dev.transform.stg__eclipse_loss.CurrencyCode, MovementDate (as-of) (unreferenced rate 0.992) | 0.0 | many_to_one (from the left) |

## Coded values

* `rate_type`: ECLIPSE (7578), CLOSE (7578), CRRNT (7578), AVG (7578). meaning: not confirmed (ECLIPSE is the type used by the existing `claims_stats_policy_summary`, per session 20)
* `currency_code`: USD (10104), GBP (10104), EUR (10104). meaning: ISO currency codes (not confirmed by a source)

## Lineage

* upstream_tables: 0, downstream_tables: 1, entity types: 3, last_seen: 2026-12-20 18:32:42 (system.access.table_lineage, last 90 days; counts only)

## Usage

* queries_30d: 49, users_30d: 2, distinct query shapes: 42 (system.query.history, word-boundary rlike)
* Common join columns (>= 2 of 20 sampled shapes): currency_code, effective_date, rate_type
* Common filter columns (>= 2 of 20 sampled shapes): currency_code, effective_date

## Data quality flags

* One constant rate per currency and rate type for every date (each currency/rate type has 1 distinct `rate_to_usd`), so the as-of choice does not change converted amounts today, but the rate type does.
* Rates end 2026-11-30, 20 days before the financial detail `valued_as_of` 2026-12-20; the as-of lookup uses the 2026-11-30 rate.

## Materialization signals

* filter_columns: currency_code (rate_type used in joins)

Profiled by session 04 (wave d2), run 139442061082799, 2026-12-20. Read-only SQL; all figures exact (every table is under 10M rows).
