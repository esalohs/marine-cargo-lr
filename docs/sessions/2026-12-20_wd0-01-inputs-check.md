# Session 01 — Inputs Check (wave d0)

## Summary

All inputs for the marine_cargo_lr build are valid and readable. The SDK config passes validation, all 15 source tables across 3 schemas in `crb_we_di_dev` are accessible, the reconciliation control CSV is readable, and the destination schemas can be created (the run-as user owns the catalog).

## SDK

* Installed: `genie_ontology_modeled_knowledge_sdk==0.1.9`
* `validate_config`: 0 errors
* All six SDK skills present in the session's skill list

## Source Tables (15)

* **crb_we_di_dev.raw** (4): client_party (4 cols), eclipse_loss (47), fx_rates (4), pas_policy (10)
* **crb_we_di_dev.transform** (3): int__eclipse_claims_rebuilt (14), int__eclipse_participations_rebuilt (10), stg__eclipse_loss (52)
* **crb_we_di_dev.published** (8): claim_policy (8), claims_stats_claim_lines (18), claims_stats_policy_summary (15), contract_check_results (6), loss_claims (24), loss_claims_financial_detail (28), report_parse_results (5), test_results (8)

## Controls

* **client_incurred_claims**: `/Volumes/crb_we_marine_uat/raw/controls/claims/incurred_by_client/incurred_by_client.csv` — readable, 220 rows, header matches expected keys and measures

## Destination

* Catalog `crb_we_marine_uat` exists (owner: ethan.lee@databricks.com)
* `dev_ethan_lee_transform`: does not exist; creatable
* `dev_ethan_lee_published`: does not exist; creatable
* No table name collisions (schemas do not exist yet)

## Supplemental Inputs

None declared.

## Access Problems

None.

## Checks

| Check | Result |
|---|---|
| validate_config 0 errors | pass |
| SDK skills present | pass |
| 15 source tables readable | pass |
| Control CSV readable | pass |
| Destination schemas creatable | pass |
| Access problems = none | pass |

## Files Changed

* `docs/inputs_report.md` (created)
