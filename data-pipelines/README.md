# marine_cargo_lr data pipelines

Declarative Automation Bundle with one Lakeflow Spark Declarative Pipeline (resource key `de_pipeline`,
name `marine_cargo_lr_pipeline`; dev deploys it as `[dev <short user>] marine_cargo_lr_pipeline`). It builds
every table in `docs/design/pipeline_design.md`, as signed off at Gate 1 (`reviews/decisions.yaml`).
Serverless, triggered, default publishing mode, SQL only (one file per table under `transformations/`).

## Configuration

| Bundle variable | Meaning | dev value |
| --- | --- | --- |
| `catalog` | destination catalog (no default; set in `.databricks/bundle/dev/variable-overrides.json`) | `crb_we_marine_uat` |
| `source_catalog` | catalog of the seven source tables (no default; overrides file) | `crb_we_di_dev` |
| `schema_prefix` | prefix of the schema names | `dev_<short user>_` |
| `transform_schema` | `${schema_prefix}transform` | `dev_ethan_lee_transform` |
| `published_schema` | `${schema_prefix}published`, the pipeline default schema | `dev_ethan_lee_published` |
| `fx_rate_type` | FX rate type for USD conversion | `ECLIPSE` |

The pipeline passes them to SQL through pipeline `configuration` as `${target_catalog}`, `${transform_schema}`,
`${published_schema}`, `${source_catalog}` and `${fx_rate_type}`. Transform tables are written with fully
qualified names; published tables use the default catalog and schema. No catalog or schema is hard-coded.
Sources are Delta tables and views read in batch (no Auto Loader); every dataset is a materialized view.

Check: `databricks bundle validate --strict --target dev` (run from this folder).

## Tables

Transform schema (`<catalog>.<transform_schema>`):

| Table | Grain | Source | File |
| --- | --- | --- | --- |
| `client` | party_id | raw.client_party | transform/client.sql |
| `fx_rate` (+ `fx_rate_quarantine`) | currency_code, rate_type, effective_date | raw.fx_rates | transform/fx_rate.sql |
| `policy` (+ `policy_quarantine`) | policy_id | raw.pas_policy, published.claim_policy, published.loss_claims | transform/policy.sql |
| `claim` (+ `claim_quarantine`) | claim_id | published.loss_claims, transform.stg__eclipse_loss (location) | transform/claim.sql |
| `claim_financial` (+ `claim_financial_quarantine`) | loss_claims_financial_detail_id (is_current) | published.loss_claims_financial_detail | transform/claim_financial.sql |
| `claim_movement` (+ `claim_movement_quarantine`) | LossId | transform.stg__eclipse_loss | transform/claim_movement.sql |
| `claim_interest_financial` | claim_id, currency_code, interest | transform.claim_movement | transform/claim_interest_financial.sql |

Published schema (`<catalog>.<published_schema>`):

| Table | Grain | Built from |
| --- | --- | --- |
| `claim_financials` | loss_claims_financial_detail_id | claim_financial, claim, client, claim_interest_financial |
| `claims_by_client_year_currency` | client_party_id, underwriting_year, currency_code | claim_financials |
| `claim_interest_financials` | claim_id, currency_code, interest | claim_interest_financial, claim, client |
| `policy_loss_ratio` | policy_id | policy, claim_financials (aggregated to policy first), claim_interest_financials |

Quarantine tables hold every candidate row a drop expectation rejects, with the failed rule names in
`failed_expectations` (array). `client` and `claim_interest_financial` have no drop rule, so no quarantine.
The resolution rules use helper columns kept in the transform tables: `is_client_resolved` (claim),
`is_claim_resolved` (claim_financial), `global_party_id_party_count` (client), `claim_client_count` (policy).

## Expectations

warn = `EXPECT`, drop = `ON VIOLATION DROP ROW`, fail = `ON VIOLATION FAIL UPDATE`. A null result counts as a
failure (conditions are wrapped in `coalesce(..., false)`).

| Table | Expectation | Action |
| --- | --- | --- |
| client | party_id_not_null | fail |
| client | not_broker_office | warn |
| client | global_party_id_unique | warn |
| fx_rate | rate_positive | drop |
| fx_rate | usd_rate_is_one | fail |
| policy | has_claim_policy | drop |
| policy | inception_not_null | drop |
| policy | premium_non_negative | drop |
| policy | premium_currency_usd | warn |
| policy | expiry_after_inception | warn |
| policy | effective_date_is_inception | warn |
| claim | client_resolves | drop |
| claim | policy_resolves | drop |
| claim | accident_within_policy | warn |
| claim | close_after_accident | warn |
| claim_financial | claim_resolves | drop |
| claim_financial | currency_valid | drop |
| claim_financial | fx_rate_available | drop |
| claim_financial | incurred_cross_foots | warn |
| claim_financial | amounts_non_negative | warn |
| claim_financial | not_inconsistent | warn |
| claim_movement | claim_resolves | drop |
| claim_movement | policy_resolves | drop |
| claim_movement | interest_valid | drop |
| claim_movement | currency_valid | drop |
| claim_movement | movement_not_future | drop |
| claim_movement | fx_rate_available | drop |
| claim_movement | settlement_date_present | warn |
| claim_movement | not_inconsistent | warn |
| claim_interest_financial | outstanding_non_negative | warn |

## How each Gate 1 answer is implemented

| Decision | Implementation |
| --- | --- |
| source_table_scope | Only the seven listed tables are read, all under `${source_catalog}`. |
| failed_join_global_client_id (accept) | Eclipse `GlobalClientId` is never joined; the client comes from `loss_claims.client_party_id`. |
| conveyance (not_available) | No conveyance column anywhere. `LocationName` is exposed only as `loss_location_name` / `loss_location_type` (`transit route` when it reads "X to Y", else `storage location`). |
| premium_basis (proceed_without) | `policy_loss_ratio.gross_premium_usd` = written gross premium (USD); incurred is converted to USD before any ratio. |
| fx_rate_type (ECLIPSE) | Bundle variable `fx_rate_type`, used in every as-of join. |
| fx_rate_date | Latest `effective_date` on or before `valued_as_of` (claim_financial) and `MovementDate` (claim_movement); kept as `fx_rate_date`. |
| premium_client_attribution | `policy.client_party_id` = the client of the policy's claims; null when the policy has no claims. `pas_policy.client_name` is not used. |
| client_grain | `client` is one row per `party_id`; the control's client_id = `client_party_id`. |
| underwriting_year | `year(pas_policy.inception)`, carried to claims through the policy. |
| general_average_definition | `claim_interest_financial` rebuilds paid indemnity, paid fees (deduplicated) and outstanding (latest movement) per participation, summed per claim, currency and interest; `is_general_average = interest = 'general average'`. |
| loss_ratio_currency (USD only) | `policy_loss_ratio` stores USD measures only; the ratio is computed in metric views. |
| control_tolerance_reading | Not computed in the pipeline: the reconciliation (session 26) passes a row and measure when diff <= max(1.0, 0.001 x control). `claims_by_client_year_currency` is the table it reads. |
| staging_filter (accept) | `claim_movement` reads `stg__eclipse_loss` as is. |
| recoveries_zero (accept) | `net_incurred = incurred_total - recovered_total` (equal to gross today). |
| data_quality_budget (accept) | Expectations as listed; budget below. |

Design deviations:

* `has_general_average` is derived in `published.claim_financials` (claim has a non-zero general average row
  in `claim_interest_financial`), not in `transform.claim`, because `claim_interest_financial` depends on
  `claim` through `claim_movement` (a cycle otherwise).
* `gross_premium_usd` is null when a policy's premium currency is not USD (flagged by `premium_currency_usd`;
  all 219 policies are USD today). The design names no FX date for premium.
* `claim_interest_financials` USD amounts apply the rebuild to each movement amount times its own
  movement-date rate.

## data-quality-budget

Expected fail counts from the Gate 1 profile (pipeline_design.md), before the first run. Session 25 replaces
them with the counts the first pipeline update reports.

| Table | Expectation | Action | Expected fails | Rows |
| --- | --- | --- | --- | --- |
| client | not_broker_office | warn | 3 | 48 |
| client | global_party_id_unique | warn | 2 | 48 |
| claim_movement | settlement_date_present | warn | 44 | 4,471 |
| every other expectation | | | 0 | |
| total | | | 49 warn rows, 0 dropped, 0 failed | |
