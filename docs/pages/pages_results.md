# UC Pages results (session 07, wave 4)

Build run 819822750933730, 2026-12-21. SDK `genie_ontology_modeled_knowledge_sdk` 0.1.9 (installed wheel). Live run: `upsert_pages(terms, RestPagesClient(ws), domain_id="domains/4103023e-5af5-4f35-b768-fb005a241142", dry_run=False, status="DRAFT")`. Dry run first: `docs/pages/pages_dry_run.md`.

* Domain: `domains/4103023e-5af5-4f35-b768-fb005a241142` (tag_key `marine-cargo-lr`), from `sdk_config.json` `pages_domain_id`. `pages_status` is not set, so the status is DRAFT.
* 29 terms parsed and merged (all from `docs/semantics/`; `docs/context/glossary_candidates/` does not exist). 29 created, 0 updated, 0 unchanged, 0 errors.
* Checks: listing the domain returned all 29 page ids, all DRAFT. A second dry run over the same terms reported 29 unchanged.
* No domain or subdomain was created. The subdomain column is the term file's `subdomain` field, not a Discover subdomain.
* Asset links (SOURCE / RELATED_ASSETS to the 4 registered metric views) were not added: SDK 0.1.9 `pages` has no link function, and plan 07 does not ask for links.

| Term | Action | Page id | Status | Domain / subdomain | Error |
|---|---|---|---|---|---|
| Accident Year | created | c0f95ffa-77b7-4bfe-a226-9bdf6ad8a3e3 | DRAFT | marine-cargo-lr / loss_ratio | none |
| Adjustment Premium | created | 195575cc-d9f8-4343-ab13-65e18f79e3ad | DRAFT | marine-cargo-lr / policy_premium | none |
| Claim Frequency | created | 1f5dc413-9bfe-4c79-b6f2-209ce77d5385 | DRAFT | marine-cargo-lr / claims_experience | none |
| Claim Severity | created | 690029c8-b7e5-4545-804a-beb0dd00dff6 | DRAFT | marine-cargo-lr / claims_experience | none |
| Claim Status | created | 6e73d0d9-0a5b-49ff-9cd8-fbe344adec11 | DRAFT | marine-cargo-lr / claims_experience | none |
| Conveyance | created | b07ee3ab-56a5-458e-a157-0eab4e98be60 | DRAFT | marine-cargo-lr / claims_experience | none |
| Declaration | created | 4ea45076-7fab-439b-9f38-f91541ca123c | DRAFT | marine-cargo-lr / policy_premium | none |
| Deposit Premium | created | 4eef54c1-4029-444a-99c4-45418a2b2ae6 | DRAFT | marine-cargo-lr / policy_premium | none |
| Earned Premium | created | 716983a7-703e-4351-9736-2e867c90957a | DRAFT | marine-cargo-lr / policy_premium | none |
| General Average | created | c9f9b433-9ce8-4243-bb47-e2a3e4084198 | DRAFT | marine-cargo-lr / claims_experience | none |
| Gross Loss Ratio | created | 73422100-8fa2-47c1-aecd-8f30e181d445 | DRAFT | marine-cargo-lr / loss_ratio | none |
| Gross Written Premium | created | 6a0fbf76-4091-466b-b287-f218abee0301 | DRAFT | marine-cargo-lr / policy_premium | none |
| Incurred Loss | created | e13e9328-5f89-4f76-a73a-9079836440b3 | DRAFT | marine-cargo-lr / claims_experience | none |
| Incurred Loss Ratio | created | 31c7206c-1e90-4a71-a931-49f246a78bcb | DRAFT | marine-cargo-lr / loss_ratio | none |
| Institute Cargo Clauses | created | ff48ee64-f3ab-49be-b11e-674c52a58c48 | DRAFT | marine-cargo-lr / policy_premium | none |
| Lloyd's Catastrophe Code | created | c22ef690-3078-4e5b-8227-9885bfac5db0 | DRAFT | marine-cargo-lr / claims_experience | none |
| Net Loss Ratio | created | e2578417-be63-4073-9605-1dc9ade89115 | DRAFT | marine-cargo-lr / loss_ratio | none |
| Open Cover | created | fffc7cda-9612-4f9b-86c6-559eadb69ea5 | DRAFT | marine-cargo-lr / policy_premium | none |
| Original Currency | created | dc01b6fc-87cf-4db8-a0b0-6a85e4b1feaa | DRAFT | marine-cargo-lr / loss_ratio | none |
| Outstanding Loss Reserve | created | 8f30280a-4440-436e-93b6-00bd6707ce20 | DRAFT | marine-cargo-lr / claims_experience | none |
| Paid Loss | created | 7fbfee0c-07c7-4a18-af13-1756117984d2 | DRAFT | marine-cargo-lr / claims_experience | none |
| Paid Loss Ratio | created | 5b724545-89cf-4381-bf54-623c723e36d9 | DRAFT | marine-cargo-lr / loss_ratio | none |
| Particular Average | created | eb0a8e7c-ed73-46ca-9805-1ea13398121d | DRAFT | marine-cargo-lr / claims_experience | none |
| Per-Conveyance Limit | created | 531d6315-b517-4780-9737-c5f015370fe4 | DRAFT | marine-cargo-lr / policy_premium | none |
| Recoveries | created | 34ddad3d-2a7a-4b85-adc7-dbc644f4c8e9 | DRAFT | marine-cargo-lr / claims_experience | none |
| Risk Code | created | 418cfd45-eb51-49b3-b65f-a3f7c07fb804 | DRAFT | marine-cargo-lr / policy_premium | none |
| Salvage | created | e57efb97-21b8-4cd6-aedc-86a45c64d7e6 | DRAFT | marine-cargo-lr / claims_experience | none |
| Subrogation | created | c2407e34-04c7-48c6-b0b9-cf6cf782c750 | DRAFT | marine-cargo-lr / claims_experience | none |
| Underwriting Year | created | 90526370-5f50-439b-abc1-5a769b586560 | DRAFT | marine-cargo-lr / loss_ratio | none |

## Tuning iteration 2 (session 13, wave 9)

Build run 819822750933730, 2026-12-21. Tuning ladder step 8 from `docs/tuning/tuning_plan_02.md`. Same call (`dry_run=True` first, then `dry_run=False`, `status="DRAFT"`, same domain). 31 terms parsed: 2 created, 1 updated, 28 unchanged, 0 errors. A dry run afterwards reported 31 unchanged.

| Term | Action | Page id | Status | Domain / subdomain | Error |
|---|---|---|---|---|---|
| Indemnity Share of Premium | created | 2a130dd9-90fc-44dd-aef6-794825e81659 | DRAFT | marine-cargo-lr / loss_ratio | none |
| Outstanding Reserves to Premium Ratio | created | 7a0c0cdc-8894-4749-bda0-84c33c5ac7b6 | DRAFT | marine-cargo-lr / loss_ratio | none |
| Paid Loss Ratio | updated (body: cross-view calculation) | 5b724545-89cf-4381-bf54-623c723e36d9 | DRAFT | marine-cargo-lr / loss_ratio | none |
