# Metric View Registration Results (session 06, wave 3)

Build run 819822750933730. Bundle `marine_cargo_lr-ontology-metric-views`, target `dev`, deployed from branch `genie-build-development` at commit 63396af.

## register_metric_views run

| Field | Value |
|---|---|
| Job id | 185259594173490 (`[dev ethan_lee] register_metric_views`) |
| Run id | 206144569303037 |
| Result state | TERMINATED SUCCESS |
| Start time | 2026-12-21 01:13:07 UTC (1797815587191 ms) |
| End time | 2026-12-21 01:15:28 UTC (1797815728362 ms) |

The run started after this build run (819822750933730) and after this session began.

| Task | Task run id | Result |
|---|---|---|
| ensure_schema | 861839038538754 | SUCCESS (schema existed, created=false; USE SCHEMA + SELECT granted to the deploying user; no grant warnings) |
| generate_manifest | 1096006371914935 | SUCCESS (4 metric views, 0 warnings) |
| register_each_mv (for_each, 4 iterations) | 310043301856090 | SUCCESS (4/4 iterations) |
| smoke_test | 865199856504681 | SUCCESS (4 passed, 0 failed) |
| cardinality_test | 344143613435480 | SUCCESS (4 views, 0 joins checked, 0 failed; no view declares joins) |

## Per-view registration (manifest.json: 4 entries)

| Metric view | YAML | Registered | Columns | Iteration run id |
|---|---|---|---|---|
| `${target_catalog}.${target_schema}.mv_marine_cargo_loss_ratio_claim_interest` | metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claim_interest.yml | yes | 20 | 397306187975841 |
| `${target_catalog}.${target_schema}.mv_marine_cargo_loss_ratio_claims` | metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claims.yml | yes | 28 | 632994673673004 |
| `${target_catalog}.${target_schema}.mv_marine_cargo_loss_ratio_client_year_currency` | metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_client_year_currency.yml | yes | 15 | 68019396179272 |
| `${target_catalog}.${target_schema}.mv_marine_cargo_loss_ratio_policy` | metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_policy.yml | yes | 20 | 110876921674139 |

Independent check: `information_schema.tables` for the resolved target schema lists all 4 names with `table_type = METRIC_VIEW` and `last_altered` 2026-12-21 01:14:39-40 UTC, inside the run window.

## Smoke and cardinality tests

* smoke_test: `SELECT MEASURE(...) ... LIMIT 1` over every measure of every view: 4/4 views passed, no failing view.
* cardinality_test: SUCCESS, no failing view. 0 joins checked, because none of the 4 views declares joins (session 05 decision).

## SDK imported by the job

Installed wheel `genie_ontology_modeled_knowledge_sdk` 0.1.9, from the job environment `sdk` dependency `<sdk_volume_path>/releases/0.1.9/genie_ontology_modeled_knowledge_sdk-0.1.9-py3-none-any.whl` (resolved by bundle summary). Not vendored: the bundle has no `src/genie_ontology_modeled_knowledge_sdk_vendored/`, so `load_sdk()` imports the installed package.

## Resolved target

`docs/registration/resolved_target.json`, from `bundle summary --target dev` (catalog, schema, warehouse_id).
