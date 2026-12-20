# Inputs Report — marine_cargo_lr

## Config

| Field | Value |
|---|---|
| target_catalog | crb_we_marine_uat |
| target_schema | published |
| domain_name | marine_cargo_loss_ratio |
| source_schemas (sdk_config) | crb_we_marine_uat.dev_ethan_lee_published |
| source_catalog_for_reads | crb_we_marine_uat |
| source_schema_for_reads | dev_ethan_lee_published |
| warehouse_id | 9b2a4bf687b0b607 |
| max_metric_views_per_agent | 30 |
| pages_domain_id | domains/4103023e-5af5-4f35-b768-fb005a241142 |
| sdk_distribution | wheel |
| sdk_version (installed) | 0.1.9 |
| validate_config errors | 0 |

### DE Sources (docs/plans/de_sources.json)

| Field | Value |
|---|---|
| request | marine cargo loss ratio by underwriting year, client and conveyance, gross and net of recoveries, in original currency and USD; track general average claims separately |
| systems | Claims and policy sources (crb_we_di_dev.raw, crb_we_di_dev.transform, crb_we_di_dev.published) |
| destination catalog | crb_we_marine_uat |
| transform_schema | dev_ethan_lee_transform |
| published_schema | dev_ethan_lee_published |
| semantic_schema | dev_ethan_lee_published |
| pipeline_bundle_dir | data-pipelines |

## Source tables

15 tables expanded from 3 schemas in system "Claims and policy sources".

### crb_we_di_dev.raw (4 tables)

| Table | Columns |
|---|---|
| crb_we_di_dev.raw.client_party | 4 |
| crb_we_di_dev.raw.eclipse_loss | 47 |
| crb_we_di_dev.raw.fx_rates | 4 |
| crb_we_di_dev.raw.pas_policy | 10 |

### crb_we_di_dev.transform (3 tables)

| Table | Columns |
|---|---|
| crb_we_di_dev.transform.int__eclipse_claims_rebuilt | 14 |
| crb_we_di_dev.transform.int__eclipse_participations_rebuilt | 10 |
| crb_we_di_dev.transform.stg__eclipse_loss | 52 |

### crb_we_di_dev.published (8 tables)

| Table | Columns |
|---|---|
| crb_we_di_dev.published.claim_policy | 8 |
| crb_we_di_dev.published.claims_stats_claim_lines | 18 |
| crb_we_di_dev.published.claims_stats_policy_summary | 15 |
| crb_we_di_dev.published.contract_check_results | 6 |
| crb_we_di_dev.published.loss_claims | 24 |
| crb_we_di_dev.published.loss_claims_financial_detail | 28 |
| crb_we_di_dev.published.report_parse_results | 5 |
| crb_we_di_dev.published.test_results | 8 |

## Controls

| Control | Path | Format | Readable | Rows | Header |
|---|---|---|---|---|---|
| client_incurred_claims | /Volumes/crb_we_marine_uat/raw/controls/claims/incurred_by_client/incurred_by_client.csv | csv | yes | 220 | client_id, underwriting_year, currency_code, incurred, paid, outstanding |

Authority: authoritative. Keys: client_id, underwriting_year, currency_code. Measures: incurred, paid, outstanding. Currency: native. As-of: 2026-12-20. Tolerance: relative 0.001, absolute 1.00.

## Destination

* **Catalog:** crb_we_marine_uat — exists (owner: ethan.lee@databricks.com)
* **transform_schema:** crb_we_marine_uat.dev_ethan_lee_transform — does not exist; creatable (user owns catalog)
* **published_schema:** crb_we_marine_uat.dev_ethan_lee_published — does not exist; creatable (user owns catalog)
* **semantic_schema:** crb_we_marine_uat.dev_ethan_lee_published — same as published_schema

No existing tables to collide with (schemas do not exist yet).

## Supplemental inputs

No `supplemental_volume_dirs` or `dashboard_inputs` declared in sdk_config.json.

## Access problems

none

## Date

2026-12-20
