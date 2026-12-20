# Session 02 (wave d1): Domain research and glossary

* Run: 139442061082799, mode `edit`, continuation 0. Branch checked read-only: genie-build-development.
* Skill: `ontology-domain-research` (user skill) loaded by name. SDK `genie_ontology_modeled_knowledge_sdk` 0.1.9 installed from the released wheel. The `%pip` magic failed in the serverless session, so the same wheel was installed with `pip` from the session shell and imported OK (`__version__` 0.1.9).
* Web searches used: 8 of 10 (terminology, KPIs, regulation, benchmarks, general average, Solvency II/GDPR, open-cover premium, recoveries/FX).
* Metadata: one `information_schema.columns` query on the source catalog for the raw, transform and published schemas (no data scans).

## Outputs
* `docs/research/01_domain_overview.md` (11 sources), `02_kpi_definitions.md` (12 KPIs with formula and proxy columns, 10 sources), `03_regulatory_context.md` (10 sources), `04_industry_benchmarks.md` (IUMI values plus `not found` rows, 5 sources), `05_domain_subdomain_proposal.md` (subdomains loss_ratio, claims_experience, policy_premium, data_quality; fx_rates and client_party shared with home loss_ratio; all 15 inputs_report tables assigned).
* `docs/semantics/`: 29 term files written in one `pages.write_terms` call; `parse_glossary` parses 29/29.

## Decisions and findings
* File names follow the skill output contract (`01_domain_overview.md`, `04_industry_benchmarks.md`). The plan file lists `01_terminology.md` and `04_benchmarks.md`, but it also says to follow the skill's output contracts. The gate only needs docs 01-04 plus 05.
* Tables are written as `<schema>.<table>`, with no catalog, so the files hold no workspace identifiers. `sdk_config.json` source_schemas points at the future published schema, which does not exist yet. The tables come from `docs/inputs_report.md`.
* Every premium-based ratio is a proxy: the sources have gross written premium only, with no earned, deposit or adjusted premium. Net loss ratio here is net of salvage and subrogation, not net of reinsurance, as the owner's domain context defines it.
* Coded columns are left for EDA (`values_from_eda: true`): general average claim type, claim status, catastrophe code, risk code/class of business, FX rate type.
* Open questions for d2/d3 sessions 04 and 23: is incurred_total gross or net of recovered_total; which columns identify the conveyance (vessel/voyage or storage location); what hereto_share_pct means; which rate_type is the USD convention.

## Checks
* Research docs 01-05 exist, each has `## Sources` with https links: pass.
* `parse_glossary('docs/semantics')` parses 29/29; every file has the required keys and sections plus a `Source tables:` line, and any `Proxy:` line comes after it: pass.
* Scanned for workspace identifiers (catalog names, user, warehouse, domain id): none found: pass.
* 05 assigns every inputs_report table: pass (15/15).

## Requests
None.
