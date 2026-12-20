# Pipeline design — marine_cargo_lr (Gate 1, round 1)

Session 23 (wave d3), run 139442061082799, 2026-12-20. Proposal only: nothing is built until Gate 1 is signed off. Review questions: `reviews/gate1-design/round-1/questions.yaml`; evidence: `reviews/gate1-design/round-1/README.md`.

Request (`docs/plans/de_sources.json`): marine cargo loss ratio by underwriting year, client and conveyance, gross and net of recoveries, in original currency and USD; general average claims tracked separately.

* Sources: the 7 tables proposed by session 20 (`docs/scope/proposed_scope.md`), all in system "Claims and policy sources" (`crb_we_di_dev`).
* Destination: transform schema `crb_we_marine_uat.dev_ethan_lee_transform`, published schema `crb_we_marine_uat.dev_ethan_lee_published` (one Lakeflow Spark Declarative Pipeline, `data-pipelines/`).
* Joins: only the proven joins in `docs/data_profiles/joins.json` are used. The failed join `stg_eclipse_loss_to_client_party` (GlobalClientId -> global_party_id, many_to_many) is not used: the client is reached through `loss_claims.client_party_id`. There are no cross-system joins (`docs/joins/joins.json` has 0 joins; one system declared).
* Quarantine: every transform table with a `drop` expectation writes the rejected rows, with the failed expectation names, to `<table>_quarantine` in the transform schema.
* Fail counts below are from read-only test queries on the current source tables (2026-12-20). The query for each is the expectation condition negated, `SELECT count(*) ... WHERE NOT (<condition>)`, on the named source; README section `data-quality-budget` lists them again with totals.
* Defaults marked (Q: id) are open Gate 1 questions; the recommended option is assumed here and will change if the owners answer otherwise.

## Transform tables

### transform.client

* Source: `crb_we_di_dev.raw.client_party` (48 rows).
* Grain / key: one row per party, `party_id`.
* Cleaning: trim names; keep `global_party_id` as an attribute only (not a join key: 1001 is on 2 parties); keep `is_broker_office`.
* Dedup: none needed (`party_id` unique, 0 nulls).
* Columns: `party_id`, `global_party_id`, `party_name` (sensitive), `is_broker_office`.

| expectation | condition | action | fails today |
|---|---|---|---|
| party_id_not_null | `party_id IS NOT NULL` | fail | 0 |
| not_broker_office | `NOT is_broker_office` | warn | 3 |
| global_party_id_unique | `global_party_id` occurs once | warn | 2 |

Quarantine: `client_quarantine` (no drop rule today; created for completeness only if a drop rule is added). The 3 broker offices have no claims (0 claims point to them); they appear only as `pas_policy.client_name` (Q: client_grain).

### transform.fx_rate

* Source: `crb_we_di_dev.raw.fx_rates` (30,312 rows).
* Grain / key: (`currency_code`, `rate_type`, `effective_date`).
* Cleaning: upper-case codes. Kept rate types: all four (ECLIPSE, CLOSE, CRRNT, AVG); the published tables use one (Q: fx_rate_type, recommended ECLIPSE).
* As-of rule: the latest `effective_date` on or before the amount's date (Q: fx_rate_date).

| expectation | condition | action | fails today |
|---|---|---|---|
| rate_positive | `rate_to_usd > 0` | drop | 0 |
| usd_rate_is_one | `currency_code <> 'USD' OR rate_to_usd = 1` | fail | 0 |

Quarantine: `fx_rate_quarantine`.

### transform.policy

* Sources: `crb_we_di_dev.raw.pas_policy` (219) joined one_to_one to `crb_we_di_dev.published.claim_policy` (219) on `pas_policy_id = policy_id` (orphan rate 0).
* Grain / key: one row per policy, `policy_id` (also `policy_number`, `claim_policy_id` unique).
* Derived: `underwriting_year = year(inception)` (Q: underwriting_year); `client_party_id` = the single `loss_claims.client_party_id` of the policy's claims (0 policies have more than one client; 10 policies have no claims and get null) (Q: premium_client_attribution). `pas_policy.client_name` is not used for the client: it names a broker office on 214 policies and never equals the claim client on the 209 policies with claims.
* Measures: `gross_premium` (USD), `hereto_share_pct`.

| expectation | condition | action | fails today |
|---|---|---|---|
| has_claim_policy | matching `claim_policy` row | drop | 0 |
| inception_not_null | `inception IS NOT NULL` | drop | 0 |
| premium_non_negative | `gross_premium >= 0` | drop | 0 |
| premium_currency_usd | `currency_code = 'USD'` | warn | 0 |
| expiry_after_inception | `expiration >= inception` | warn | 0 |
| effective_date_is_inception | `claim_policy.policy_effective_date = inception` | warn | 0 |

Quarantine: `policy_quarantine`.

### transform.claim

* Source: `crb_we_di_dev.published.loss_claims` (223).
* Grain / key: one row per claim, `claim_id` (also `broker_claim_number` unique).
* Matching: `client_party_id -> client.party_id` (many_to_one, orphan 0); `claim_policy_id -> policy.claim_policy_id` (many_to_one, orphan 0).
* Derived: `policy_id`, `underwriting_year` (from policy); `conveyance` (Q: conveyance; null until a source is given, or the `LocationName` proxy if the owners accept it); `has_general_average` (from `claim_interest_financial`).
* Always-null columns dropped: `claimant_name`, `litigation_description`, `error_details`.

| expectation | condition | action | fails today |
|---|---|---|---|
| client_resolves | client exists | drop | 0 |
| policy_resolves | policy exists | drop | 0 |
| accident_within_policy | `accident_date BETWEEN policy_effective_date AND policy_expiration_date` | warn | 0 |
| close_after_accident | `close_date IS NULL OR close_date >= accident_date` | warn | 0 |

Quarantine: `claim_quarantine`.

### transform.claim_financial

* Source: `crb_we_di_dev.published.loss_claims_financial_detail` (447), filter `is_current`.
* Grain / key: one row per claim participation, `loss_claims_financial_detail_id`.
* Matching: `claim_id -> claim.claim_id` (many_to_one, orphan 0); FX as-of on (`currency_code`, `valued_as_of`) for the chosen rate type (many_to_one, orphan 0; current rows use the 2026-11-30 rate).
* Measures (native): `incurred_total`, `paid_total`, `outstanding_total`, `recovered_total`, `net_incurred = incurred_total - recovered_total`, plus claim/expense parts. USD: each times `rate_to_usd`; `fx_rate_type`, `fx_rate_date` kept.
* Dropped: `*_medical` (always 0), `error_details` (always empty).

| expectation | condition | action | fails today |
|---|---|---|---|
| claim_resolves | claim exists | drop | 0 |
| currency_valid | `currency_code IN ('USD','GBP','EUR')` | drop | 0 |
| fx_rate_available | as-of rate found | drop | 0 |
| incurred_cross_foots | `abs(incurred_total - paid_total - outstanding_total) <= 0.005` | warn | 0 |
| amounts_non_negative | incurred, paid, outstanding, recovered `>= 0` | warn | 0 |
| not_inconsistent | `NOT is_inconsistent` | warn | 0 |

Quarantine: `claim_financial_quarantine`.

### transform.claim_movement

* Source: `crb_we_di_dev.transform.stg__eclipse_loss` (4,471). The 82 rows of `raw.eclipse_loss` not in staging all have a `BrokerClaimNumber` not starting `B0801` and belong to 4 claims that are not in `loss_claims`; staging is used as is (Q: staging_filter).
* Grain / key: one row per movement, `LossId`.
* Matching: `BrokerClaimNumber -> claim.broker_claim_number` (many_to_one, orphan 0); `PASPolicyId -> policy.policy_id` (many_to_one, orphan 0); FX as-of on (`CurrencyCode`, `MovementDate`).
* Cleaning: `interest` lower-cased and trimmed; `part_id`, `mv_id` from `LossKey`; always-null columns dropped (`IncidentEndDate`, `CATStartdate`, `CATEnddate`, `lloydscatastrophecode`, `Error_Details`).

| expectation | condition | action | fails today |
|---|---|---|---|
| claim_resolves | claim exists | drop | 0 |
| policy_resolves | policy exists | drop | 0 |
| interest_valid | `interest IN ('cargo','expenses','general average')` | drop | 0 |
| currency_valid | `CurrencyCode IN ('USD','GBP','EUR')` | drop | 0 |
| movement_not_future | `MovementDate <= current_date()` | drop | 0 |
| fx_rate_available | as-of rate found | drop | 0 |
| settlement_date_present | `ActualSettlementDate IS NOT NULL` | warn | 44 |
| not_inconsistent | `IsInconsistent = 0` | warn | 0 |

Quarantine: `claim_movement_quarantine`.

### transform.claim_interest_financial

* Source: `transform.claim_movement`.
* Grain / key: (`claim_id`, `currency_code`, `interest`).
* Rule (the source project's documented Appendix A/C rebuild, as in `crb_we_di_dev.transform.int__eclipse_claims_rebuilt`): per participation, paid indemnity = abs(sum of signed `PaidIndemnity` excluding `expenses`), paid fees = abs(sum of de-duplicated `PaidFees`), outstanding = balance on the latest movement; then summed per claim, currency and interest. `is_general_average = (interest = 'general average')`.
* Test today: summed over interests the rule equals `loss_claims_financial_detail` per claim and currency (224 of 224 claim x currency pairs within 1.00 for paid and outstanding). General average: 1 claim (USD) has non-zero amounts, 91,000 paid indemnity.

| expectation | condition | action | fails today |
|---|---|---|---|
| outstanding_non_negative | `outstanding >= 0` | warn | 0 |

Quarantine: none (no drop rule).

## Published tables

### published.claim_financials

* Grain / key: one row per current claim participation, `loss_claims_financial_detail_id` (447 rows today).
* Feeds: `claim_financial`, `claim`, `policy`, `client`, `fx_rate`.
* Dimensions: `claim_id`, `broker_claim_number`, `claim_status_code`, `client_party_id`, `client_name`, `policy_id`, `policy_number`, `underwriting_year`, `currency_code`, `conveyance`, `has_general_average`, `valued_as_of`, `fx_rate_type`, `fx_rate_date`.
* Measures: gross `incurred`, `paid`, `outstanding`, `recovered`, `net_incurred` in native currency and in USD (`*_usd`).

### published.claims_by_client_year_currency

* Grain / key: (`client_party_id`, `underwriting_year`, `currency_code`) (220 rows today).
* Feeds: `published.claim_financials` aggregated.
* Measures: `incurred`, `paid`, `outstanding`, `recovered`, `net_incurred` (native), USD versions, `claim_count`.
* Reproduces the authoritative control `client_incurred_claims` directly (see below).

### published.claim_interest_financials

* Grain / key: (`claim_id`, `currency_code`, `interest`).
* Feeds: `claim_interest_financial`, `claim`, `policy`, `fx_rate`.
* Dimensions: claim, client, policy, underwriting year, currency, `interest`, `is_general_average`.
* Measures: `paid_indemnity`, `paid_fees`, `outstanding`, `incurred = paid_indemnity + paid_fees + outstanding` (native and USD). This is the table for tracking general average separately (Q: general_average_definition).

### published.policy_loss_ratio

* Grain / key: one row per policy, `policy_id` (219 rows).
* Feeds: `policy`, `claim_financials` (aggregated to policy before the join, so premium does not fan out), `claim_interest_financials` (general average part).
* Dimensions: `policy_number`, `underwriting_year`, `client_party_id` (null for the 10 policies without claims), `inception`, `expiration`.
* Measures: `gross_premium_usd`, `incurred_usd`, `net_incurred_usd`, `general_average_incurred_usd`, `claim_count`. Loss ratio = sum(incurred_usd) / sum(gross_premium_usd) at any grain (computed in the metric views, not stored as a ratio). Loss ratio in USD only (Q: loss_ratio_currency).

Test today (ECLIPSE, latest rate on or before 2026-12-20): gross loss ratio by underwriting year 2021 0.4634, 2022 0.0350, 2023 0.0470, 2024 0.0653, 2025 0.0378; 2026 premium 1,000,000 with no claims. Net equals gross (recoveries 0). The rate type moves these by at most 0.00005 (README `fx-rate-type`).

## Authoritative controls

### client_incurred_claims

* Control: `/Volumes/crb_we_marine_uat/raw/controls/claims/incurred_by_client/incurred_by_client.csv`, keys (`client_id`, `underwriting_year`, `currency_code`), measures incurred, paid, outstanding, native currency, as of 2026-12-20, tolerance relative 0.001 / absolute 1.0.
* Rule that reproduces it: `published.claims_by_client_year_currency` with `client_id = client_party_id`, `underwriting_year = year(pas_policy.inception)`, `currency_code` native, incurred / paid / outstanding = sum of `incurred_total` / `paid_total` / `outstanding_total` over current financial rows.
* Test query result (this session, on the source tables): 220 control rows, 220 matched, 220 within tolerance, 220 source keys (no extra). Totals: control incurred 24,668,994.00 / paid 24,598,994.00 / outstanding 70,000.00; source the same; largest row difference 0.00.
* Within tolerance: yes. Tolerance read as |control - source| <= max(1.0, 0.001 x |control|) per row and measure (Q: control_tolerance_reading).
* Not covered by the control: recoveries, premium, USD conversion and general average.
