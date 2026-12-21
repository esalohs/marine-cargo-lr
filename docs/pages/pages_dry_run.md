# UC Pages dry run (session 07, wave 4)

Build run 819822750933730. SDK `genie_ontology_modeled_knowledge_sdk` 0.1.9 (installed wheel). `upsert_pages(terms, RestPagesClient(ws), domain_id=..., dry_run=True, status="DRAFT")`.

* Domain: `domains/4103023e-5af5-4f35-b768-fb005a241142` (tag_key `marine-cargo-lr`, subtitle "Loss Ratio for Marine Cargo"), from `sdk_config.json` `pages_domain_id`.
* Inputs: `docs/semantics/` gave 29 terms (29 distinct titles, case insensitive). `docs/context/glossary_candidates/` does not exist, so nothing was merged in.
* Result: 29 planned creates, 0 updates, 0 unchanged, 0 errors. No page with any of these titles existed in the domain.
* 22 terms share a title with pages in other domains (`collision_other_domain`). These are for information only: the SDK matches and writes pages only inside the target domain, and DRAFT titles do not need to be unique.

| Term | Planned action | Subdomain | Same-title pages in other domains |
|---|---|---|---|
| Accident Year | create | loss_ratio | 3 |
| Adjustment Premium | create | policy_premium | 1 |
| Claim Frequency | create | claims_experience | 3 |
| Claim Severity | create | claims_experience | 1 |
| Claim Status | create | claims_experience | 3 |
| Conveyance | create | claims_experience | 1 |
| Declaration | create | policy_premium | 0 |
| Deposit Premium | create | policy_premium | 3 |
| Earned Premium | create | policy_premium | 4 |
| General Average | create | claims_experience | 3 |
| Gross Loss Ratio | create | loss_ratio | 1 |
| Gross Written Premium | create | policy_premium | 1 |
| Incurred Loss | create | claims_experience | 3 |
| Incurred Loss Ratio | create | loss_ratio | 0 |
| Institute Cargo Clauses | create | policy_premium | 1 |
| Lloyd's Catastrophe Code | create | claims_experience | 0 |
| Net Loss Ratio | create | loss_ratio | 3 |
| Open Cover | create | policy_premium | 3 |
| Original Currency | create | loss_ratio | 0 |
| Outstanding Loss Reserve | create | claims_experience | 0 |
| Paid Loss | create | claims_experience | 3 |
| Paid Loss Ratio | create | loss_ratio | 3 |
| Particular Average | create | claims_experience | 2 |
| Per-Conveyance Limit | create | policy_premium | 0 |
| Recoveries | create | claims_experience | 2 |
| Risk Code | create | policy_premium | 0 |
| Salvage | create | claims_experience | 1 |
| Subrogation | create | claims_experience | 1 |
| Underwriting Year | create | loss_ratio | 3 |

Subdomain is the term file's `subdomain` field (structure from `docs/research/05_domain_subdomain_proposal.md`). No Discover subdomains were created; that is opt-in and not approved for this session.
