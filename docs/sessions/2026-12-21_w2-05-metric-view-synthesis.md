# Session 05 (wave 2): Metric View YAML Synthesis

Run 819822750933730, 2026-12-21. Mode edit, read-only SQL. Skill `ontology-mv-synthesis` loaded by name (user skill). SDK wheel 0.1.9 installed from `/Volumes/crb_we_wtw_agentic_de_dev/ontology_sdk/sdk_wheels/releases/0.1.9/` (`__version__` 0.1.9). Git folder on `genie-build-development` (checked read-only). No Git commands, no registration, no DDL.

## Inputs
* Designed on the published tables (`sdk_config.json` source_schemas `dev_ethan_lee_published`): `docs/data_profiles/published/*.md` and its `data_model_summary.md`, `reviews/decisions.yaml` (Gate 1 and 2), `docs/research/02_kpi_definitions.md`, `docs/research/05_domain_subdomain_proposal.md`.
* `docs/context/`: no supplemental inputs (00_source_inventory.md), so business rules come from decisions.yaml and research.

## Metric views (folder `ontology-metric-views/metric_views/marine_cargo_loss_ratio/`)
| view | source (published) | grain | subdomain | joins |
|---|---|---|---|---|
| mv_marine_cargo_loss_ratio_policy | policy_loss_ratio (219 rows) | policy | loss_ratio | none |
| mv_marine_cargo_loss_ratio_claims | claim_financials (447) | claim participation | claims_experience | none |
| mv_marine_cargo_loss_ratio_claim_interest | claim_interest_financials (670) | claim x currency x interest | claims_experience | none |
| mv_marine_cargo_loss_ratio_client_year_currency | claims_by_client_year_currency (220) | client x UW year x currency (reconciled to control) | claims_experience | none |

No joins were added. The 4 verified many_to_one joins (claim tables -> policy_loss_ratio, claim tables -> claims_by_client_year_currency) only add attributes the claim tables already carry, and reading premium through them fans out (data_model_summary.md). The 2 many_to_many joins are excluded as instructed. So no `rely` blocks and no `# verified:` lines are needed.

The policy_premium subdomain from the research proposal has no view of its own: written premium only exists on policy_loss_ratio, which is in the loss_ratio view.

## KPI -> metric view
| KPI (02_kpi_definitions.md) | view | measure | note |
|---|---|---|---|
| Incurred Loss Ratio / Gross Loss Ratio | policy | Written Gross Loss Ratio | written gross premium USD (decision premium_basis), USD only |
| Net Loss Ratio | policy | Net Written Loss Ratio | equals gross today (recoveries 0) |
| Paid Loss Ratio | not available | - | policy_loss_ratio has no paid_usd; paid from claim tables over premium would fan out. See requests |
| Incurred Loss | claims (also policy, client_year_currency) | Gross Incurred Loss (USD / Original Currency) | case reserves only |
| Recoveries | claims, client_year_currency | Recoveries (USD / Original Currency) | 0 today |
| Earned Premium | not available | Written Gross Premium (USD) in policy | only written premium exists (decision premium_basis) |
| Adjusted vs Deposit Premium | not available | - | not computable (research) |
| Claim Frequency | policy | Claim Frequency per Policy | proxy, no exposure units |
| Claim Severity | claims (and policy) | Claim Severity (USD) | |
| General Average Incurred | claim_interest (and policy) | General Average Incurred (USD), General Average Claim Count, General Average Share of Incurred | GA claims counted with non-zero amount |
| Accident Year Loss Ratio | not available | - | no accident date in the published layer |

Conveyance: dropped from scope by Gate 1 decision `conveyance`; `Loss Location Type` (transit route / storage location) is exposed under that name in the claims view.

No two-formula KPIs needed an owner decision: the premium basis was decided at Gate 1.

## Materialization ranking
| view | joins | source rows | score | headline KPI | materialized |
|---|---|---|---|---|---|
| policy | 0 | 219 | 0 | yes (loss ratio) | no |
| claims | 0 | 447 | 0 | no | no |
| claim_interest | 0 | 670 | 0 | no | no |
| client_year_currency | 0 | 220 | 0 | no | no |

The policy view meets the headline-KPI threshold, but the published profiles state that no materialization is needed at these sizes (< 1,000 rows; the hot_table signal is pipeline and test traffic only), and the skill says to use the profiles' thresholds when they differ. No materialization blocks.

## Checks
* `python -m genie_ontology_modeled_knowledge_sdk.mv_yaml validate metric_views` (SDK 0.1.9): exit 0, `4 file(s) checked: 0 error(s), 0 warning(s)`. Run on a byte-identical copy in /tmp (the workspace path is not readable from the serverless process cwd).
* `manifest.build_manifest` + `manifest.write_manifest`: 4 entries sorted by name; `validate_manifest_json` returns [] from the bundle root.
* `mv_yaml.render_ddl` with dev params: no `${` left in any DDL.
* Read-only column check: `SELECT <every source column referenced> FROM crb_we_marine_uat.dev_ethan_lee_published.<table> LIMIT 0` succeeded for all 4 views (11, 23, 17, 15 columns).
* No literal catalog or schema in any `source:` (only `${source_catalog}.${source_schema}`).
* Platform dry run: skipped, no `sql.ddl` authorization. Registration (session 06) is the first platform check of FILTER references to dimensions and measure composition.

## Requests
* session 05 -> build owner (normal): add `paid_usd` to published `policy_loss_ratio` so a Paid Loss Ratio at policy grain can be added without fan-out.

## Files
* ontology-metric-views/metric_views/marine_cargo_loss_ratio/*.yml (4 files)
* ontology-metric-views/metric_views/manifest.json
