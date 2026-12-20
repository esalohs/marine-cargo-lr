# Data Model Summary — marine_cargo_loss_ratio

Session 04 (wave d2), run 139442061082799, 2026-12-20. Scope: the 7 tables included in `docs/scope/proposed_scope.md`. All figures exact (full-table read-only SQL). Join measures and queries are in `docs/data_profiles/joins.json` (validated with `genie_ontology_modeled_knowledge_sdk.joins.load`, SDK 0.1.9: 0 problems).

## Tables

| table | rows | grain | primary_key | role | profile |
|---|---|---|---|---|---|
| crb_we_di_dev.raw.client_party | 48 | one row per client or broker-office party | party_id | dimension | [client_party.md](client_party.md) |
| crb_we_di_dev.raw.fx_rates | 30,312 | one row per currency, rate type and effective date | currency_code, rate_type, effective_date | reference | [fx_rates.md](fx_rates.md) |
| crb_we_di_dev.raw.pas_policy | 219 | one row per policy (PAS policy record) | policy_id | dimension | [pas_policy.md](pas_policy.md) |
| crb_we_di_dev.transform.stg__eclipse_loss | 4,471 | one row per Eclipse claim movement (LossId) for a participation, currency and interest | LossId | fact | [stg__eclipse_loss.md](stg__eclipse_loss.md) |
| crb_we_di_dev.published.claim_policy | 219 | one row per claim policy, mapping to one PAS policy | claim_policy_id | bridge | [claim_policy.md](claim_policy.md) |
| crb_we_di_dev.published.loss_claims | 223 | one row per claim | claim_id | dimension | [loss_claims.md](loss_claims.md) |
| crb_we_di_dev.published.loss_claims_financial_detail | 447 | one row per claim participation with current financials in native currency | loss_claims_financial_detail_id | fact | [loss_claims_financial_detail.md](loss_claims_financial_detail.md) |

All primary keys verified by pattern C (0 duplicate keys, 0 null keys). No table has declared constraints. All 7 tables are in the system "Claims and policy sources".

## Entity-relationship diagram

Generated from `joins.json` (not hand-drawn). The failed join is shown with a `FAILED` label.

```mermaid
erDiagram
    loss_claims }o--|| client_party : "client_party_id = party_id"
    loss_claims }o--|| claim_policy : "claim_policy_id = claim_policy_id"
    claim_policy ||--|| pas_policy : "pas_policy_id = policy_id"
    loss_claims_financial_detail }o--|| loss_claims : "claim_id = claim_id"
    stg__eclipse_loss }o--|| pas_policy : "PASPolicyId = policy_id"
    stg__eclipse_loss }o--|| loss_claims : "BrokerClaimNumber = broker_claim_number"
    stg__eclipse_loss }o--o{ client_party : "FAILED GlobalClientId = global_party_id"
    stg__eclipse_loss }o--|| claim_policy : "PolicyNumber = policy_number"
    loss_claims_financial_detail }o--|| fx_rates : "as-of currency_code, valued_as_of (ECLIPSE)"
    stg__eclipse_loss }o--|| fx_rates : "as-of CurrencyCode, MovementDate (ECLIPSE)"
```

## Joins

| left | right | keys | verified_cardinality | orphan_rate | query_used |
|---|---|---|---|---|---|
| published.loss_claims | raw.client_party | client_party_id = party_id | many_to_one | 0.0 | joins.json `loss_claims_to_client_party` (grouped-key counts + left anti join) |
| published.loss_claims | published.claim_policy | claim_policy_id = claim_policy_id | many_to_one | 0.0 | joins.json `loss_claims_to_claim_policy` |
| published.claim_policy | raw.pas_policy | pas_policy_id = policy_id | one_to_one | 0.0 | joins.json `claim_policy_to_pas_policy` |
| published.loss_claims_financial_detail | published.loss_claims | claim_id = claim_id | many_to_one | 0.0 | joins.json `financial_detail_to_loss_claims` |
| transform.stg__eclipse_loss | raw.pas_policy | PASPolicyId = policy_id | many_to_one | 0.0 | joins.json `stg_eclipse_loss_to_pas_policy` |
| transform.stg__eclipse_loss | published.loss_claims | BrokerClaimNumber = broker_claim_number | many_to_one | 0.0 | joins.json `stg_eclipse_loss_to_loss_claims` |
| transform.stg__eclipse_loss | raw.client_party | GlobalClientId = global_party_id | many_to_many (status failed) | 0.0 | joins.json `stg_eclipse_loss_to_client_party` |
| transform.stg__eclipse_loss | published.claim_policy | PolicyNumber = policy_number | many_to_one | 0.0 | joins.json `stg_eclipse_loss_to_claim_policy` |
| published.loss_claims_financial_detail | raw.fx_rates (rate_type = 'ECLIPSE') | currency_code = currency_code, as-of valued_as_of >= effective_date | many_to_one | 0.0 | joins.json `financial_detail_to_fx_rates_asof` (latest rate on or before the date) |
| transform.stg__eclipse_loss | raw.fx_rates (rate_type = 'ECLIPSE') | CurrencyCode = currency_code, as-of MovementDate >= effective_date | many_to_one | 0.0 | joins.json `stg_eclipse_loss_to_fx_rates_asof` |

Notes:

* Max rows per key on the many side: claims per party 16, claims per claim policy 4, participations per claim 4, movements per policy 86, movements per claim 40, financial rows per (currency, date) 167, movements per (currency, date) 132.
* Right keys not referenced: 5 of 48 parties (0.1042), 10 of 219 claim policies / PAS policies (0.0457).
* `stg_eclipse_loss_to_client_party` is failed: `global_party_id` 1001 belongs to 2 parties. Resolution: reach the client through `stg_eclipse_loss_to_loss_claims` then `loss_claims_to_client_party`.
* FX as-of: the financial detail snapshot (valued_as_of 2026-12-20) uses the 2026-11-30 rate (20-day lag; rates end 2026-11-30). Movement dates match a rate on the same day (lag 0).
* Loss ratio path: loss_claims_financial_detail -> loss_claims -> claim_policy -> pas_policy, all many_to_one or one_to_one, so claim amounts do not fan out. Premium must be aggregated at policy grain before it is joined to claims (pas_policy is the one side).

## Materialization candidates

| table | signals |
|---|---|
| crb_we_di_dev.raw.pas_policy | hot_table (62 queries in 30 days, top 2 of 7), multi_join, fan_out (premium read through claim or movement rows double counts) |
| crb_we_di_dev.published.loss_claims | hot_table (57 queries in 30 days), multi_join |
| crb_we_di_dev.published.loss_claims_financial_detail | multi_join (loss ratio numerator, needs FX join) |
| crb_we_di_dev.transform.stg__eclipse_loss | multi_join (general average split by `interest`) |

No table is over 10M rows, so no large_table signal. Candidate: a policy-grain loss ratio table (premium + USD incurred) built from the loss ratio path.

## Data quality flags

* Recoveries are 0 on every row in both `stg__eclipse_loss` (4 recovery columns) and `loss_claims_financial_detail` (`recovered_*`): net equals gross in current data.
* `pas_policy.gross_premium` is USD only, 3 distinct values (sum 136,000,000); no earned or net premium.
* Financial detail amounts are in 3 native currencies (USD 167, GBP 154, EUR 126 rows); they are not additive without FX.
* FX rates are one constant value per currency and rate type over all dates; the rate type choice (ECLIPSE assumed) changes the USD result, the date does not.
* `client_party.global_party_id` is not unique (1001 on 2 parties).
* No column codes conveyance; `LocationName` (2 values) and `loss_claims.risk_location_id` (2 values) align for 222 of 223 claims and are only a candidate proxy.
* General average appears only in `stg__eclipse_loss.interest` (`general average` on 1,342 movements); published claims have single-valued `coverage_type` and `claim_scope_code`.
* Always-null columns: `loss_claims.claimant_name`, `litigation_description`, `error_details`; `stg__eclipse_loss.IncidentEndDate`, `CATStartdate`, `CATEnddate`, `lloydscatastrophecode`, `Error_Details`.
* 10 policies have no claims; 2 policies incept 2026-01-01.
* `stg__eclipse_loss` has 4,471 rows vs 4,553 in `raw.eclipse_loss` (session 20 finding, not re-measured).

## Not available

* Size and file counts for the 4 materialized views (DESCRIBE DETAIL not supported) and DESCRIBE HISTORY for them (cadence from information_schema last_altered).
* A conveyance attribute (Gate 1 Q1).
* Premium in currencies other than USD, earned premium or net premium (Q2).
* A source-confirmed FX rate type and date rule (Q3).
* Reconciliation of the 82 raw rows missing from staging (Q4); raw.eclipse_loss is out of scope.
* Catastrophe codes (always null).
