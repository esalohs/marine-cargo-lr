# Proposed Source Scope — marine_cargo_lr

Session 20 (wave d1), run 139442061082799, 2026-12-20. Gate 1 asks the owners to confirm this list.

Request (from `docs/plans/de_sources.json`): marine cargo loss ratio by underwriting year, client and conveyance, gross and net of recoveries, in original currency and USD; track general average claims separately.

Table list: the 15 tables in `docs/inputs_report.md`. Pinned decisions: none (`reviews/decisions.yaml` does not exist; `pinned_decisions` is empty). Pipeline-internal tables (`__materialization_*`, `event_log_*`) are skipped.

## Method

All figures come from read-only queries run in this session: `DESCRIBE DETAIL` (Delta tables), `crb_we_di_dev.information_schema.tables` (table type, `last_altered`), and one aggregate per table (`COUNT(*)`, `COUNT(DISTINCT col)` and null counts for every column, `MIN`/`MAX` of date and timestamp columns). A key is a column (or column set) with distinct count = row count and no nulls. Composite keys were checked with `COUNT(DISTINCT a, b, ...)`. Low-cardinality value distributions were read with `GROUP BY ... LIMIT 15`; no row-level values of name or description columns were read.

Layer rule: schema `raw` = raw; `transform` with `stg__` = staged, `int__` = intermediate; schema `published` = published. In `crb_we_di_dev.transform` and `crb_we_di_dev.published`, the business tables are materialized views (pipeline `d1645157-...` output); `contract_check_results`, `report_parse_results` and `test_results` are managed Delta tables.

## System: Claims and policy sources (crb_we_di_dev.raw, crb_we_di_dev.transform, crb_we_di_dev.published)

| table | layer | rows | keys | recommended | reason |
|---|---|---|---|---|---|
| crb_we_di_dev.raw.client_party | raw | 48 | `party_id` (also `party_name` unique) | include | Client dimension; `party_id` is the target of `loss_claims.client_party_id` (the control's `client_id`). No curated copy exists. 3 rows are broker offices (`is_broker_office = true`). |
| crb_we_di_dev.raw.eclipse_loss | raw | 4,553 | `LossId`, `LossKey` | exclude | Raw Eclipse movements; `stg__eclipse_loss` has every column plus `interest` (needed for general average). Duplicate of a better layer, but see open question 4 (82 rows not in staging). |
| crb_we_di_dev.raw.fx_rates | raw | 30,312 | (`currency_code`, `rate_type`, `effective_date`) | include | Needed for USD conversion. Currencies USD, GBP, EUR; rate types ECLIPSE, CLOSE, CRRNT, AVG; `effective_date` 2020-01-01 to 2026-11-30. |
| crb_we_di_dev.raw.pas_policy | raw | 219 | `policy_id`, `policy_number` | include | Only source of `gross_premium` (loss ratio denominator), `inception` (underwriting year, as in the control) and `hereto_share_pct`. Inception 2021-01-01 to 2026-01-01. All rows `currency_code = USD`, `risk_covered = CARGO INTERNATIONAL`. |
| crb_we_di_dev.transform.int__eclipse_claims_rebuilt | intermediate (MV) | 670 | (`PolicyNumber`, `BrokerClaimNumber`, `CurrencyCode`, `interest`) | exclude | Claim x currency x interest totals (paid, fees, outstanding) without recoveries; derivable from `stg__eclipse_loss`. Useful only as a cross-check of the general average split (223 general average rows). |
| crb_we_di_dev.transform.int__eclipse_participations_rebuilt | intermediate (MV) | 447 | `part_id` | exclude | Participation-level financials with the same row count as `loss_claims_financial_detail` (447), which is the published version and adds recoveries. Duplicate of a better layer. |
| crb_we_di_dev.transform.stg__eclipse_loss | staged (MV) | 4,471 | `LossId`, `LossKey` | include | Movement-level gross amounts, all four recovery columns (salvage, subrogation, indemnity, estimated), native `CurrencyCode` (USD, GBP, EUR), `ParticipationType` and `interest` (cargo 1,782, expenses 1,347, general average 1,342). Only table with both recoveries and the general average flag. `MovementDate` 2021-03-01 to 2026-01-15. |
| crb_we_di_dev.published.claim_policy | published (MV) | 219 | `claim_policy_id`, `claim_policy_key`, `pas_policy_id`, `policy_number` | include | Bridge from `loss_claims.claim_policy_id` to `pas_policy` (policy, inception, premium). One row per policy. |
| crb_we_di_dev.published.claims_stats_claim_lines | published (MV) | 449 | (`policy_number`, `broker_claim_number`, `currency_code`, `interest`, `kind`) | exclude | Existing report output. `interest = general average` has 1 row here against 223 in `int__eclipse_claims_rebuilt`, so it does not track general average; no recoveries. |
| crb_we_di_dev.published.claims_stats_policy_summary | published (MV) | 219 | `policy_number` | exclude | Existing policy-level loss ratio report (USD only, `fx_rate_type = ECLIPSE`, valuation 2026-12-20); no client, conveyance, recoveries or general average. Candidate cross-check for Gate 2, not a source. |
| crb_we_di_dev.published.contract_check_results | published (Delta) | 54 | (`run_id`, `table_name`, `check_name`) | exclude | Source pipeline QA metadata (all 54 checks passed). No business data. |
| crb_we_di_dev.published.loss_claims | published (MV) | 223 | `claim_id`, `claim_key`, `loss_id` (also `carrier_claim_number`, `broker_claim_number` unique) | include | Claim dimension: `client_party_id`, `claim_policy_id`, status, accident and close dates. One row per claim; all rows `MARINE_CARGO`. Accident date 2021-02-15 to 2025-02-15. |
| crb_we_di_dev.published.loss_claims_financial_detail | published (MV) | 447 | `loss_claims_financial_detail_id`, `loss_claims_financial_detail_key`, `claim_movement_settlement_id`, `claim_party_role_relationship_id` | include | Current incurred, paid, outstanding and recovered amounts per claim in native currency (USD 167, GBP 154, EUR 126); all rows `is_current = true`, `valued_as_of` 2026-12-20, matching the control's as-of. Most curated financial table; no `interest`, so general average comes from `stg__eclipse_loss`. (`incurred_total` and `paid_total` are also unique in the data; not business keys.) |
| crb_we_di_dev.published.report_parse_results | published (Delta) | 4 | `scenario` | exclude | PDF parse test output of the source project (scenarios S1-S4). No business data. |
| crb_we_di_dev.published.test_results | published (Delta) | 2,007 | (`run_id`, `category`, `scenario`, `check_name`) | exclude | Source project test results (all passed). No business data. |

Summary: 7 include (`client_party`, `fx_rates`, `pas_policy`, `stg__eclipse_loss`, `claim_policy`, `loss_claims`, `loss_claims_financial_detail`), 8 exclude.

### Last modified

| table | last modified | source |
|---|---|---|
| raw.client_party | 2026-12-20 14:42:57 | DESCRIBE DETAIL |
| raw.eclipse_loss | 2026-12-20 14:42:40 | DESCRIBE DETAIL |
| raw.fx_rates | 2026-12-20 14:42:53 | DESCRIBE DETAIL |
| raw.pas_policy | 2026-12-20 14:42:48 | DESCRIBE DETAIL |
| transform.int__eclipse_claims_rebuilt | 2026-12-20 14:44:02 | information_schema last_altered |
| transform.int__eclipse_participations_rebuilt | 2026-12-20 14:44:01 | information_schema last_altered |
| transform.stg__eclipse_loss | 2026-12-20 14:43:49 | information_schema last_altered |
| published.claim_policy | 2026-12-20 14:43:49 | information_schema last_altered |
| published.claims_stats_claim_lines | 2026-12-20 14:44:02 | information_schema last_altered |
| published.claims_stats_policy_summary | 2026-12-20 14:44:02 | information_schema last_altered |
| published.contract_check_results | 2026-12-20 14:45:30 | DESCRIBE DETAIL |
| published.loss_claims | 2026-12-20 14:43:57 | information_schema last_altered |
| published.loss_claims_financial_detail | 2026-12-20 14:44:05 | information_schema last_altered |
| published.report_parse_results | 2026-12-20 14:48:51 | DESCRIBE DETAIL |
| published.test_results | 2026-12-20 14:48:52 | DESCRIBE DETAIL |

### Duplicates across layers

* `raw.eclipse_loss` (4,553) -> `transform.stg__eclipse_loss` (4,471) -> `int__eclipse_claims_rebuilt` (670, claim x currency x interest) and `int__eclipse_participations_rebuilt` (447) -> `published.loss_claims_financial_detail` (447). Proposal: staging for movements, recoveries and general average; published financial detail for current claim financials.
* `raw.pas_policy` (219) and `published.claim_policy` (219): the published table is a bridge only (no premium), so both are kept.
* `claims_stats_*`: existing reports built on the same sources; excluded as sources.

## Open questions

1. **Conveyance.** No column holds a conveyance (sea, air, road, rail). The candidates are single-valued: `ClaimType = Cargo`, `ClassOfBusiness = Marine Cargo`, `RiskCode = V` in all 4,553 Eclipse rows; `risk_covered = CARGO INTERNATIONAL` in all 219 policies; `coverage_type = Marine Cargo` in all claims. Where does conveyance come from?
2. **Premium currency.** `pas_policy.gross_premium` is USD on all 219 policies, while claims are in USD, GBP and EUR. Is a loss ratio in original currency wanted for non-USD claims against a USD premium, or only in USD? There is no net premium column; confirm "net" applies to recoveries on losses only.
3. **FX rate type.** `fx_rates` has four rate types (ECLIPSE, CLOSE, CRRNT, AVG). The existing policy summary uses ECLIPSE. Which one and at which date (movement, valuation)? Rates end 2026-11-30, before the control as-of 2026-12-20.
4. **Staging filter.** `stg__eclipse_loss` has 82 fewer rows than `raw.eclipse_loss` (4,471 vs 4,553). The rule that drops them should be confirmed before the pipeline relies on staging.
5. **General average definition.** General average is the `interest` value `general average` in staging (1,342 movements; 223 claim x currency rows in `int__eclipse_claims_rebuilt`), but only 1 row in `claims_stats_claim_lines`. Confirm `interest` is the right flag and that the claim-lines report is not the reference.
6. **Client grain.** `client_party` has 48 parties (3 broker offices, 47 distinct `global_party_id`); the control has 43 distinct `client_id` in 220 rows. Confirm whether broker offices are excluded or roll up to a global client (`global_party_id`).
7. **Underwriting year.** Proposed as `year(pas_policy.inception)` (as the control uses). Policy inceptions run to 2026-01-01 but claims (Eclipse policy inception) only to 2025-01-01, so underwriting year 2026 has premium but no claims.
