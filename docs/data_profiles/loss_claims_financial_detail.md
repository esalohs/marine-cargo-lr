# Profile: crb_we_di_dev.published.loss_claims_financial_detail

* Rows: 447 | Size: n/a (materialized view) | Files: n/a (materialized view) | Figures: exact
* Grain: one row per claim participation (settlement/party role) with current financials in native currency | Primary key: loss_claims_financial_detail_id (verified by pattern C: 0 duplicate keys, 0 null keys on the full table) | Role: fact
* Update cadence: pipeline-refreshed materialized view, last refresh 2026-12-20 14:44:05 (information_schema.tables last_altered; DESCRIBE HISTORY not available: EXPECT_TABLE_NOT_VIEW.NO_ALTERNATIVE)
* Storage: materialized view (DESCRIBE DETAIL not supported for materialized views); clustering: none; partitioning: none; declared constraints: none

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| loss_claims_financial_detail_id | bigint | 0.0 | 447 | 1.0 | key |  |
| loss_claims_financial_detail_key | string | 0.0 | 447 | 1.0 | text | sensitive (values withheld); avg length 33.5 |
| claim_id | bigint | 0.0 | 223 | 0.4989 | fk |  |
| claim_movement_settlement_id | bigint | 0.0 | 447 | 1.0 | key |  |
| claim_party_role_relationship_id | bigint | 0.0 | 447 | 1.0 | key |  |
| currency_code | string | 0.0 | 3 | 0.0067 | fk | native (original) currency |
| error_details | string | 0.0 | 1 | 0.0022 | dimension | single value (empty string) |
| consistency_grade | string | 0.0 | 1 | 0.0022 | dimension | single value |
| incurred_claim | decimal(18,2) | 0.0 | 436 | 0.9754 | measure |  |
| incurred_medical | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| incurred_expense | decimal(18,2) | 0.0 | 81 | 0.1812 | measure |  |
| incurred_total | decimal(18,2) | 0.0 | 447 | 1.0 | measure | loss ratio numerator candidate |
| paid_claim | decimal(18,2) | 0.0 | 436 | 0.9754 | measure |  |
| paid_medical | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| paid_expense | decimal(18,2) | 0.0 | 78 | 0.1745 | measure |  |
| paid_total | decimal(18,2) | 0.0 | 447 | 1.0 | measure |  |
| outstanding_claim | decimal(18,2) | 0.0 | 5 | 0.0112 | measure |  |
| outstanding_medical | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| outstanding_expense | decimal(18,2) | 0.0 | 3 | 0.0067 | measure |  |
| outstanding_total | decimal(18,2) | 0.0 | 5 | 0.0112 | measure |  |
| recovered_claim | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| recovered_medical | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| recovered_expense | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| recovered_total | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| is_inconsistent | boolean | 0.0 | 1 | 0.0022 | dimension | single value |
| is_current | boolean | 0.0 | 1 | 0.0022 | dimension | single value |
| valued_as_of | date | 0.0 | 1 | 0.0022 | date | single value |
| etl_updated_date | timestamp | 0.0 | 1 | 0.0022 | date | single value |

## Value distributions

Amounts are in native currency; sums below mix USD, GBP and EUR and are not additive without FX.

* `currency_code`: USD (167), GBP (154), EUR (126)
* `error_details`: empty string (447); `consistency_grade`: High (447)
* `incurred_claim`: min 0.00, max 12000000.00, avg 54916.5749, sum 24547709.0
* `incurred_expense`: min 0.00, max 6000.00, avg 271.3311, sum 121285.0
* `incurred_total`: min 0.00, max 12006000.00, avg 55187.906, sum 24668994.0
* `paid_claim`: min 0.00, max 12000000.00, avg 54764.4497, sum 24479709.0
* `paid_expense`: min 0.00, max 6000.00, avg 266.8568, sum 119285.0
* `paid_total`: min 0.00, max 12006000.00, avg 55031.3065, sum 24598994.0
* `outstanding_claim`: sum 68000.0; 0.00 (443), 19600.00 (1), 29400.00 (1), 7600.00 (1), 11400.00 (1)
* `outstanding_expense`: sum 2000.0; 0.00 (443), 400.00 (2), 600.00 (2)
* `outstanding_total`: sum 70000.0; 0.00 (443), 20000.00 (1), 30000.00 (1), 8000.00 (1), 12000.00 (1)
* `incurred_medical`, `paid_medical`, `outstanding_medical`, `recovered_claim`, `recovered_medical`, `recovered_expense`, `recovered_total`: 0.00 (447)
* `is_inconsistent`: False (447); `is_current`: True (447); `valued_as_of`: 2026-12-20 (447)
* `etl_updated_date`: 2026-12-20 14:44:02 on all 447 rows

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| claim_id | crb_we_di_dev.published.loss_claims.claim_id | 0.0 | many_to_one |
| currency_code, valued_as_of | crb_we_di_dev.raw.fx_rates.currency_code, effective_date (as-of, rate_type = 'ECLIPSE') | 0.0 | many_to_one |

## Coded values

* `currency_code`: USD (167), GBP (154), EUR (126). meaning: ISO currency code of the amounts (not confirmed by a source)
* `is_current`: True (447). meaning: not confirmed beyond the label

## Lineage

* upstream_tables: 2, downstream_tables: 0, entity types: 3, last_seen: 2026-12-20 18:33:18 (system.access.table_lineage, last 90 days; counts only)

## Usage

* queries_30d: 50, users_30d: 2, distinct query shapes: 50 (system.query.history, word-boundary rlike)
* Common join columns (>= 2 of 20 sampled shapes): claim_id, currency_code, valued_as_of
* Common filter columns (>= 2 of 20 sampled shapes): is_current

## Data quality flags

* All `recovered_*` columns are 0 on every row: net equals gross in current data.
* `*_medical` columns are always 0; `error_details` is an empty string on every row.
* No `interest`: general average cannot be split here; it comes from `stg__eclipse_loss`.
* All rows `is_current = true`, `valued_as_of = 2026-12-20` (snapshot, matches the control as-of).
* Amounts are native currency (3 currencies); USD totals need the as-of FX join.

## Materialization signals

* multi_join (loss ratio numerator)
* filter_columns: currency_code, is_current

Profiled by session 04 (wave d2), run 139442061082799, 2026-12-20. Read-only SQL; all figures exact (every table is under 10M rows).
