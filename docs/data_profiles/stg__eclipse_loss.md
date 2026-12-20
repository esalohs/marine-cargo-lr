# Profile: crb_we_di_dev.transform.stg__eclipse_loss

* Rows: 4,471 | Size: n/a (materialized view) | Files: n/a (materialized view) | Figures: exact
* Grain: one row per Eclipse claim movement (LossId) for a participation, currency and interest | Primary key: LossId (verified by pattern C: 0 duplicate keys, 0 null keys on the full table); `LossKey` also unique | Role: fact
* Update cadence: pipeline-refreshed materialized view, last refresh 2026-12-20 14:43:49 (information_schema.tables last_altered; DESCRIBE HISTORY not available: EXPECT_TABLE_NOT_VIEW.NO_ALTERNATIVE)
* Storage: materialized view (DESCRIBE DETAIL not supported for materialized views); clustering: none; partitioning: none; declared constraints: none

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| source_catalog | string | 0.0 | 1 | 0.0002 | dimension | single value |
| source_schema | string | 0.0 | 1 | 0.0002 | dimension | single value |
| LossId | string | 0.0 | 4471 | 1.0 | key | sensitive (values withheld); avg length 36.0 |
| LossKey | string | 0.0 | 4471 | 1.0 | text | sensitive (values withheld); avg length 64.9 |
| DataSourceInstanceId | int | 0.0 | 1 | 0.0002 | dimension | single value |
| GlobalClientId | int | 0.0 | 43 | 0.0096 | fk |  |
| PolicyNumber | string | 0.0 | 209 | 0.0467 | fk |  |
| PolicyInception | date | 0.0 | 5 | 0.0011 | date |  |
| PolicyExpiration | date | 0.0 | 5 | 0.0011 | date |  |
| CarrierClaimNumber | string | 0.0 | 447 | 0.1 | dimension |  |
| BrokerClaimNumber | string | 0.0 | 223 | 0.0499 | fk |  |
| ClaimDescription | string | 0.0 | 2 | 0.0004 | text | sensitive (values withheld); avg length 32.0 |
| ClaimStatus | string | 0.0 | 2 | 0.0004 | dimension |  |
| ClassOfBusiness | string | 0.0 | 1 | 0.0002 | dimension | single value |
| ClaimType | string | 0.0 | 1 | 0.0002 | dimension | single value |
| CleansedClientName | string | 0.0 | 45 | 0.0101 | text | sensitive (values withheld); avg length 23.2 |
| ClientName | string | 0.0 | 45 | 0.0101 | text | sensitive (values withheld); avg length 23.2 |
| IncidentDate | date | 0.0 | 5 | 0.0011 | date |  |
| IncidentEndDate | date | 1.0 | 0 | 0.0 | date | always null |
| DateClaimOpened | date | 0.0 | 5 | 0.0011 | date |  |
| ClaimsReported | timestamp | 0.0 | 5 | 0.0011 | date |  |
| LocationName | string | 0.0 | 2 | 0.0004 | dimension | conveyance candidate (not confirmed) |
| DetailedLossLocation | string | 0.0 | 2 | 0.0004 | dimension |  |
| CATStartdate | date | 1.0 | 0 | 0.0 | date | always null |
| CATEnddate | date | 1.0 | 0 | 0.0 | date | always null |
| lloydscatastrophecode | string | 1.0 | 0 | 0.0 | dimension | always null |
| ParticipationName | string | 0.0 | 2 | 0.0004 | text | sensitive (values withheld); avg length 39.5 |
| ParticipationDescription | string | 0.0 | 1 | 0.0002 | text | sensitive (values withheld); single value; avg length 30.0 |
| ParticipationType | string | 0.0 | 3 | 0.0007 | dimension |  |
| PaidIndemnity | decimal(19,4) | 0.0 | 877 | 0.1962 | measure | movement amount |
| OutstandingClaim | decimal(19,4) | 0.0 | 5 | 0.0011 | measure |  |
| TotalIncurred | decimal(19,4) | 0.0 | 1914 | 0.4281 | measure | movement amount |
| PaidFees | decimal(19,4) | 0.0 | 295 | 0.066 | measure | movement amount |
| OutStandingFees | decimal(19,4) | 0.0 | 4 | 0.0009 | measure |  |
| RecoverySalvage | decimal(19,4) | 0.0 | 1 | 0.0002 | measure | single value |
| RecoverySubrogation | decimal(19,4) | 0.0 | 1 | 0.0002 | measure | single value |
| RecoveryIndemnity | decimal(19,4) | 0.0 | 1 | 0.0002 | measure | single value |
| RecoveryEstimated | decimal(19,4) | 0.0 | 1 | 0.0002 | measure | single value |
| RiskCode | string | 0.0 | 1 | 0.0002 | dimension | single value |
| CurrencyCode | string | 0.0 | 3 | 0.0007 | fk | original currency |
| ActualSettlementDate | date | 0.0098 | 21 | 0.0047 | date |  |
| MovementDate | date | 0.0 | 21 | 0.0047 | date | FX as-of date candidate |
| IsActive | boolean | 0.0 | 2 | 0.0004 | dimension |  |
| PASPolicyId | int | 0.0 | 209 | 0.0467 | fk |  |
| PASPolicySectionId | int | 0.0 | 209 | 0.0467 | fk |  |
| LastUpdatedDate | timestamp | 0.0 | 21 | 0.0047 | date |  |
| ConsistencyGrade | string | 0.0 | 1 | 0.0002 | dimension | single value |
| Error_Details | string | 1.0 | 0 | 0.0 | dimension | always null |
| IsInconsistent | int | 0.0 | 1 | 0.0002 | dimension | single value |
| part_id | string | 0.0 | 447 | 0.1 | dimension |  |
| mv_id | string | 0.0 | 5 | 0.0011 | dimension |  |
| interest | string | 0.0 | 3 | 0.0007 | dimension | general average split |

## Value distributions

Top lists are capped at 20 values; lists for columns with more distinct values are not exhaustive.

* `source_catalog`: crb_we_di_dev (4471); `source_schema`: raw (4471); `DataSourceInstanceId`: 50000 (4471)
* `GlobalClientId`: min 1001, max 2039; 43 distinct; top 20: 1001 (342), 1002 (122), then 100 rows each for the other 18 shown
* `PolicyInception`: min 2021-01-01, max 2025-01-01; 2025-01-01 (926), 2024-01-01 (911), 2023-01-01 (894), 2021-01-01 (880), 2022-01-01 (860)
* `PolicyExpiration`: min 2021-12-31, max 2025-12-31; 2025-12-31 (926), 2024-12-31 (911), 2023-12-31 (894), 2021-12-31 (880), 2022-12-31 (860)
* `ClaimStatus`: Closed (4427), Open (44)
* `ClassOfBusiness`: Marine Cargo (4471); `ClaimType`: Cargo (4471); `RiskCode`: V (4471)
* `IncidentDate`: min 2021-02-15, max 2025-02-15; 2025-02-15 (926), 2024-02-15 (911), 2023-02-15 (894), 2021-02-15 (880), 2022-02-15 (860)
* `DateClaimOpened`: min 2021-02-20, max 2025-02-20 (5 values, same yearly counts as IncidentDate)
* `ClaimsReported`: min 2021-02-20 10:00:00, max 2025-02-20 10:00:00 (5 values)
* `LocationName`: Canada to Finland (2242), Fictional Harbour Terminal (2229); `DetailedLossLocation`: same two values and counts
* `ParticipationType`: UW (2239), Consortium (1121), Pool (1111)
* `PaidIndemnity`: min -12000000.0000, max 12000000.0000, avg 4.0707, sum 18200.0
* `OutstandingClaim`: min 0.0000, max 29400.0000, sum 68000.0; 0.0000 (4467), 29400.0000 (1), 11400.0000 (1), 19600.0000 (1), 7600.0000 (1)
* `TotalIncurred`: min -12006000.0000, max 12006000.0000, avg 41.4717, sum 185420.0
* `PaidFees`: min -6000.0000, max 6000.0000, avg 10.6719, sum 47714.0
* `OutStandingFees`: min 0.0000, max 600.0000, sum 51506.0; 0.0000 (3129), 37.0000 (1338), 600.0000 (2), 400.0000 (2)
* `RecoverySalvage`, `RecoverySubrogation`, `RecoveryIndemnity`, `RecoveryEstimated`: 0.0000 (4471)
* `CurrencyCode`: USD (1669), GBP (1542), EUR (1260)
* `ActualSettlementDate`: min 2021-03-01, max 2026-01-15; 21 distinct (top 20 range from 86 to 276 rows)
* `MovementDate`: min 2021-03-01, max 2026-01-15; 21 distinct (top 20 range from 86 to 276 rows)
* `IsActive`: False (4016), True (455)
* `PASPolicyId`: min 12021, max 500199; `PASPolicySectionId`: min 120211, max 5001991
* `LastUpdatedDate`: min 2021-03-01 12:00:00, max 2026-01-15 12:00:00; 21 distinct
* `ConsistencyGrade`: High (4471); `IsInconsistent`: 0 (4471)
* `mv_id`: 0002 (1338), 0001 (1338), 0000 (1338), 0003 (451), 0004 (6)
* `interest`: cargo (1782), expenses (1347), general average (1342)

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| PASPolicyId | crb_we_di_dev.raw.pas_policy.policy_id | 0.0 | many_to_one |
| BrokerClaimNumber | crb_we_di_dev.published.loss_claims.broker_claim_number | 0.0 | many_to_one |
| GlobalClientId | crb_we_di_dev.raw.client_party.global_party_id | 0.0 | many_to_many (join marked failed; use BrokerClaimNumber -> loss_claims.client_party_id) |
| PolicyNumber | crb_we_di_dev.published.claim_policy.policy_number | 0.0 | many_to_one |
| CurrencyCode, MovementDate | crb_we_di_dev.raw.fx_rates.currency_code, effective_date (as-of, rate_type = 'ECLIPSE') | 0.0 | many_to_one |

## Coded values

* `ClaimStatus`: Closed (4427), Open (44). meaning: not confirmed beyond the label
* `RiskCode`: V (4471). meaning: Lloyd's risk code; single value `V` (meaning of `V` not confirmed from data)
* `ClassOfBusiness`: Marine Cargo (4471). meaning: not confirmed
* `ClaimType`: Cargo (4471). meaning: not confirmed
* `lloydscatastrophecode`: always null; no catastrophe codes recorded
* `interest`: cargo (1782), expenses (1347), general average (1342). meaning: `general average` marks general average movements (glossary term General Average); `cargo` and `expenses` not confirmed beyond the label
* `ParticipationType`: UW (2239), Consortium (1121), Pool (1111). meaning: not confirmed
* `mv_id`: 0002 (1338), 0001 (1338), 0000 (1338), 0003 (451), 0004 (6). meaning: not confirmed (movement sequence per participation)
* `IsActive`: False (4016), True (455). meaning: not confirmed
* `CurrencyCode`: USD (1669), GBP (1542), EUR (1260). meaning: original currency of the amounts
* `LocationName`: Canada to Finland (2242), Fictional Harbour Terminal (2229). meaning: not confirmed. `Canada to Finland` reads as a voyage and `Fictional Harbour Terminal` as a storage location; candidate conveyance proxy (see data_model_summary.md)
* Glossary terms list `raw.eclipse_loss.ClaimStatus`, `RiskCode`, `ClassOfBusiness`, `ClaimType`, `lloydscatastrophecode`; raw.eclipse_loss is excluded from scope, so the values above are from the staged copy of the same columns.

## Lineage

* upstream_tables: 1, downstream_tables: 5, entity types: 3, last_seen: 2026-12-20 18:32:33 (system.access.table_lineage, last 90 days; counts only)

## Usage

* queries_30d: 16, users_30d: 1, distinct query shapes: 10 (system.query.history, word-boundary rlike)
* Common join columns (>= 2 of 10 sampled shapes): brokerclaimnumber, currencycode, movementdate, paidfees, part_id, policynumber
* Common filter columns (>= 2 of 10 sampled shapes): interest, lastupdateddate, movementdate, mv_id, paidfees, paidindemnity, policynumber

## Data quality flags

* All four recovery columns (`RecoverySalvage`, `RecoverySubrogation`, `RecoveryIndemnity`, `RecoveryEstimated`) are 0 on every row: net of recoveries equals gross in the current data.
* Movement amounts include reversals (`PaidIndemnity`, `TotalIncurred`, `PaidFees` have negative values); sums over movements are net movements, and `OutstandingClaim` / `OutStandingFees` are per-movement snapshots, not additive.
* `IncidentEndDate`, `CATStartdate`, `CATEnddate`, `lloydscatastrophecode`, `Error_Details` are always null; `ActualSettlementDate` null on 0.98% of rows.
* Single-valued: `RiskCode = V`, `ClaimType = Cargo`, `ClassOfBusiness = Marine Cargo`; none of them distinguishes conveyance or general average. General average is only in `interest`.
* `GlobalClientId` joins `client_party.global_party_id` many_to_many (value 1001); use `BrokerClaimNumber` -> `loss_claims.client_party_id` for the client.
* 4,471 rows against 4,553 in `raw.eclipse_loss` (session 20 finding, not re-measured here).

## Materialization signals

* multi_join (general average split joins to loss_claims and pas_policy)
* filter_columns: interest, mv_id (categorical)

Profiled by session 04 (wave d2), run 139442061082799, 2026-12-20. Read-only SQL; all figures exact (every table is under 10M rows).
