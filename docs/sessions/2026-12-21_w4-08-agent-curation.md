# Session 08 (wave 4): Genie Agent Curation

Run 819822750933730, 2026-12-21. Mode edit, allow_execute (read-only SQL only). Skill `ontology-agent-curation` loaded by name (user skill). SDK wheel 0.1.9 installed from `/Volumes/crb_we_wtw_agentic_de_dev/ontology_sdk/sdk_wheels/releases/0.1.9/` (`__version__` 0.1.9). Git folder on `genie-build-development` (checked read-only). No Git commands, no deploys, no Genie API writes.

## Inputs
* `ontology-metric-views/metric_views/manifest.json`: 4 metric views. All 4 are registered per `docs/registration/registration_results.md` (run 206144569303037, SUCCESS).
* `sdk_config.json`: `max_metric_views_per_agent` 30; `config_warnings` returned none.
* `docs/research/02_kpi_definitions.md`, `05_domain_subdomain_proposal.md`, the 4 metric view YAMLs, `docs/data_profiles/published/data_model_summary.md`, and the session 05 and 06 summaries. `docs/context/`: no supplemental inputs.

## Agent plan
`geniespace.plan_agents(mvs, max_per_agent=30)` (limit `effective_max_per_agent(30)` = 30) returned **one agent**, `marine_cargo_loss_ratio_agent`, with all 4 views (4 <= 30). The plan was not overridden by hand.

| metric view | subdomain |
|---|---|
| mv_marine_cargo_loss_ratio_policy | loss_ratio |
| mv_marine_cargo_loss_ratio_claims | claims_experience |
| mv_marine_cargo_loss_ratio_claim_interest | claims_experience |
| mv_marine_cargo_loss_ratio_client_year_currency | claims_experience |

## Agent content
**Sample questions (9), each mapped to a research KPI:**
* Written gross loss ratio by underwriting year (Incurred/Gross Loss Ratio, policy view)
* Top 10 clients by gross incurred loss USD (Incurred Loss, claims view)
* General average incurred USD and its share of incurred (General Average Incurred, claim_interest view)
* Claim frequency per policy by underwriting year (Claim Frequency, policy view)
* Average claim severity USD by underwriting year (Claim Severity, claims view)
* Open claims and their outstanding reserve USD (Incurred Loss components / Claim Status, claims view)
* Gross incurred in original currency by client, year and currency (Incurred Loss, client_year_currency view)
* Loss ratio excluding vs including general average by underwriting year (Gross Loss Ratio / GA, policy view)
* Year-over-year change in written premium and loss ratio (time comparison, policy view)

**Text instructions (2), with reasons:**
1. Premium and loss ratios come only from the policy view; never combine premium with a claim-level view. Reason: this is a rule across views (claim tables fan out premium, data_model_summary.md) that no single metric view can encode.
2. Earned/adjusted premium, a paid loss ratio and accident-year figures are not available; say so instead of substituting. Reason: these research KPIs have no measure (session 05 KPI map), so no metric view can carry this.

**Example SQL (2, multi-step only, `MEASURE()` syntax, tokenized):** top 10 clients by gross incurred (ranking), and the year-over-year premium and loss ratio change (window `LAG`). Both were rendered against the resolved target and passed `EXPLAIN` and returned rows (for example underwriting year 2021: premium 45.5M USD, loss ratio 0.463).

**Join specs: none.** No metric view pair has a verified join: the 4 many_to_one joins in data_model_summary.md are between the source tables and fan out premium, the other 2 are many_to_many, and session 05 added no joins.

## Files
* `ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json`: written with the workspace import API (RAW, overwrite); the sha256 of the read-back file matches the `space_to_json` text (4,948 bytes).
* `ontology-genie-agents/resources/genie_agents.yml`: replaced the template `ontology_agent` entry with `marine_cargo_loss_ratio_agent`. It keeps the same warehouse, parent_path and permissions, with `file_path: ../.rendered/marine_cargo_loss_ratio_agent.geniespace.json`. There is no old `agents/ontology_agent.geniespace.json` placeholder file, so there is nothing to delete.
* `docs/domain_manifest.yml`: output of `write_domain_manifest(plans, ...)`. This is a **proposal only**: the domain `marine_cargo_loss_ratio` with subdomains claims_experience (3 views) and loss_ratio (1 view), both pointing at the one agent. Creating UC domains is an opt-in step for the owner; no domain API was called.
* Build artifact (gitignored, not committed): `ontology-genie-agents/.rendered/marine_cargo_loss_ratio_agent.geniespace.json`, rendered for `bundle validate`.

## Checks
* `validate_space`: [] on the built document, the read-back file and the rendered file.
* Tokenization: the committed file has no `crb_we_marine_uat`, `dev_ethan_lee` or warehouse id; the identifiers are `${target_catalog}.${target_schema}.<view>`.
* Registration coverage: all 4 identifiers are registered views.
* `geniespace render agents .rendered --params docs/registration/resolved_target.json --check`: rc 0, "target schema and 4 identifiers resolve". This was run in-process on a /tmp copy. The subprocess form failed with `default auth: runtime` in the serverless REPL, and the in-process run on the /Workspace path rendered nothing. The rendered copy was then uploaded to `.rendered/` (hash matches, no unresolved tokens).
* `bundle validate --strict --target dev`: Validation OK for `ontology-genie-agents` and for `ontology-metric-views`.
* `EXPLAIN` of both example SQLs on the resolved target: OK.

## Requests
* None blocking. This repeats session 05's request to the owner: adding `paid_usd` to published `policy_loss_ratio` would allow a Paid Loss Ratio measure, and then text instruction 2 could be shortened.
