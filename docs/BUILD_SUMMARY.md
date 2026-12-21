# Build Summary: marine_cargo_lr (domain marine_cargo_loss_ratio)

Written by session G3 (wave a2), build run 553213168822553 (job 1122633073975402), 2026-12-21, on branch `genie-build-development` at 1ee01a9. Earlier runs of this build: 139442061082799, 1099518326895600, 1048389536213420, 752245994868295, 819822750933730 (status files under `.build-status/`).

* SDK: `genie_ontology_modeled_knowledge_sdk` 0.1.9 (installed wheel, `__version__` 0.1.9).
* genie-build-waves: v0.2.1 (deployed copy `VERSION.txt`).
* Bundle target: `dev`. Scores and reconciliation are build checks on development data (`crb_we_di_dev` sources), not client results.

## Deployed assets

### Pipeline

* `[dev ethan_lee] marine_cargo_lr_pipeline` (bundle `data-pipelines/`, resource `de_pipeline`): [pipeline 7be43481-e152-4bf0-a964-66df69f6b28e](/pipelines/7be43481-e152-4bf0-a964-66df69f6b28e), converged update [22abb83c-1a6c-4df6-adb1-67b2b43dd1cb](/pipelines/7be43481-e152-4bf0-a964-66df69f6b28e/updates/22abb83c-1a6c-4df6-adb1-67b2b43dd1cb) (COMPLETED). Design: [design/pipeline_design.md](design/pipeline_design.md).

### Transform tables (`crb_we_marine_uat.dev_ethan_lee_transform`)

* [client](/explore/data/crb_we_marine_uat/dev_ethan_lee_transform/client)
* [fx_rate](/explore/data/crb_we_marine_uat/dev_ethan_lee_transform/fx_rate)
* [policy](/explore/data/crb_we_marine_uat/dev_ethan_lee_transform/policy)
* [claim](/explore/data/crb_we_marine_uat/dev_ethan_lee_transform/claim)
* [claim_financial](/explore/data/crb_we_marine_uat/dev_ethan_lee_transform/claim_financial)
* [claim_movement](/explore/data/crb_we_marine_uat/dev_ethan_lee_transform/claim_movement)
* [claim_interest_financial](/explore/data/crb_we_marine_uat/dev_ethan_lee_transform/claim_interest_financial)

### Published tables (`crb_we_marine_uat.dev_ethan_lee_published`)

* [claim_financials](/explore/data/crb_we_marine_uat/dev_ethan_lee_published/claim_financials)
* [claims_by_client_year_currency](/explore/data/crb_we_marine_uat/dev_ethan_lee_published/claims_by_client_year_currency)
* [claim_interest_financials](/explore/data/crb_we_marine_uat/dev_ethan_lee_published/claim_interest_financials)
* [policy_loss_ratio](/explore/data/crb_we_marine_uat/dev_ethan_lee_published/policy_loss_ratio)

Reconciliation against the `client_incurred_claims` control: [reconciliation/results.md](reconciliation/results.md).

### Metric views (`crb_we_marine_uat.dev_ethan_lee_published`)

Registered by `register_metric_views` job 185259594173490, run 206144569303037 (SUCCESS; smoke and cardinality tests SUCCESS). Details: [registration/registration_results.md](registration/registration_results.md).

* [mv_marine_cargo_loss_ratio_claim_interest](/explore/data/crb_we_marine_uat/dev_ethan_lee_published/mv_marine_cargo_loss_ratio_claim_interest)
* [mv_marine_cargo_loss_ratio_claims](/explore/data/crb_we_marine_uat/dev_ethan_lee_published/mv_marine_cargo_loss_ratio_claims)
* [mv_marine_cargo_loss_ratio_client_year_currency](/explore/data/crb_we_marine_uat/dev_ethan_lee_published/mv_marine_cargo_loss_ratio_client_year_currency)
* [mv_marine_cargo_loss_ratio_policy](/explore/data/crb_we_marine_uat/dev_ethan_lee_published/mv_marine_cargo_loss_ratio_policy)

YAML: `ontology-metric-views/metric_views/marine_cargo_loss_ratio/`.

### UC Pages

29 glossary pages, status DRAFT, in Discover domain `domains/4103023e-5af5-4f35-b768-fb005a241142` (tag key `marine-cargo-lr`). Page ids per term: [pages/pages_results.md](pages/pages_results.md). Not yet linked to the metric views (SDK 0.1.9 has no link function).

### Genie Agent

* `[dev ethan_lee] Marine Cargo Loss Ratio Agent` (bundle `ontology-genie-agents`, resource `marine_cargo_loss_ratio_agent`): [space 01f1fcdf47231666aac1d6c9886a8b73](/genie/rooms/01f1fcdf47231666aac1d6c9886a8b73). Deployment and probe: [deployment/deployment_results.md](deployment/deployment_results.md).
* Final benchmark (iteration 4): tuning 81.6% (93/114), holdout 94.9% (37/39), overall 85.0% (130/153); stop rule reached at iteration 4. [tuning/tuning_summary.md](tuning/tuning_summary.md).
* Independent report simulation: 93.8%. [evaluation/report_simulation_results.md](evaluation/report_simulation_results.md).

## Review rounds

| Gate | Round | Sheet | Outcome | Answered by | Answered on |
|---|---|---|---|---|---|
| Gate 1 (design) | 1 | [questions.yaml](../reviews/gate1-design/round-1/questions.yaml), [README.md](../reviews/gate1-design/round-1/README.md) | approved | ethan.lee@databricks.com | 2026-12-20 |
| Gate 2 (data) | 1 | [questions.yaml](../reviews/gate2-data/round-1/questions.yaml), [README.md](../reviews/gate2-data/round-1/README.md) | approved | ethan.lee@databricks.com | 2026-12-20 |
| Gate 3 (acceptance) | 1 | [questions.yaml](../reviews/gate3-acceptance/round-1/questions.yaml), [README.md](../reviews/gate3-acceptance/round-1/README.md) | approved | ethan.lee@databricks.com | 2026-12-21 |

All answers are in the ledger [reviews/decisions.yaml](../reviews/decisions.yaml) (28 decisions: 15 design, 2 data, 11 acceptance).

### Gate 3 follow-ups (accepted for a next build)

* Fix r3_t07: carry `accident_date` and `close_date` into `published.claim_financials` and `mv_marine_cargo_loss_ratio_claims`.
* Fix r4_t08: add a Paid Loss Ratio measure to `mv_marine_cargo_loss_ratio_policy`.
* Ambiguity answers: x-019 both Claim Severity measures side by side by underwriting year; x-040 recoveries by underwriting year only (tighten the Recoveries (USD) comment); x-055 add an Expenses Incurred (USD) measure; a-034 add a General Average Incurred (USD) measure; b-020 fix the benchmark answer to count per underwriting year and original currency.
* Accepted as is: score basis, no benchmark defects, 16 remaining join-issue and filter failures.

## Entity-relationship diagram

Generated from joins.json. Interactive version with measures and SQL: [erd.html](erd/erd.html).
```mermaid
erDiagram
  CLIENT_PARTY {
    key party_id PK
  }
  FX_RATES {
    key currency_code PK
    key rate_type PK
    key effective_date PK
  }
  PAS_POLICY {
    key policy_id PK
  }
  STG__ECLIPSE_LOSS {
    key LossId PK
  }
  CLAIM_POLICY {
    key claim_policy_id PK
  }
  LOSS_CLAIMS {
    key claim_id PK
  }
  LOSS_CLAIMS_FINANCIAL_DETAIL {
    key loss_claims_financial_detail_id PK
  }
  LOSS_CLAIMS }o--|| CLIENT_PARTY : "client_party_id = party_id"
  LOSS_CLAIMS }o--|| CLAIM_POLICY : "claim_policy_id = claim_policy_id"
  CLAIM_POLICY ||--|| PAS_POLICY : "pas_policy_id = policy_id"
  LOSS_CLAIMS_FINANCIAL_DETAIL }o--|| LOSS_CLAIMS : "claim_id = claim_id"
  STG__ECLIPSE_LOSS }o--|| PAS_POLICY : "PASPolicyId = policy_id"
  STG__ECLIPSE_LOSS }o--|| LOSS_CLAIMS : "BrokerClaimNumber = broker_claim_number"
  STG__ECLIPSE_LOSS }o..o{ CLIENT_PARTY : "FAILED: GlobalClientId = global_party_id"
  STG__ECLIPSE_LOSS }o--|| CLAIM_POLICY : "PolicyNumber = policy_number"
  LOSS_CLAIMS_FINANCIAL_DETAIL }o--|| FX_RATES : "currency_code = currency_code"
  STG__ECLIPSE_LOSS }o--|| FX_RATES : "CurrencyCode = currency_code"
```
