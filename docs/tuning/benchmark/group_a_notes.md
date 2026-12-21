# Benchmark notes: view group A (session 10a)

* Run: build job run 819822750933730, wave 6, 2026-12-21.
* Views (first half of `ontology-metric-views/metric_views/manifest.json` by name): `mv_marine_cargo_loss_ratio_claim_interest`, `mv_marine_cargo_loss_ratio_claims`.
* File: `docs/tuning/benchmark/group_a.yml`, 38 questions (`a-001` to `a-038`): 22 on `mv_marine_cargo_loss_ratio_claims`, 16 on `mv_marine_cargo_loss_ratio_claim_interest`. No cross-view questions (session 10c).
* SDK: installed wheel `genie_ontology_modeled_knowledge_sdk` 0.1.9 (`__version__` = 0.1.9).
* Expected SQL: tokenized `${target_catalog}.${target_schema}`, rendered with `docs/registration/resolved_target.json` (crb_we_marine_uat.dev_ethan_lee_published) and run read-only through the Statement Execution API on warehouse `9b2a4bf687b0b607`. Every statement reached SUCCEEDED; the ids below are from the final run against the committed file (loaded with `benchmark.load_questions`).

## Statement states

| id | state | statement_id | rows |
|---|---|---|---|
| a-001 | SUCCEEDED | 01f1fce1-4851-16a4-abdf-7e63057246fe | 1 |
| a-002 | SUCCEEDED | 01f1fce1-48c0-1e83-b11f-14f8afae3d47 | 1 |
| a-003 | SUCCEEDED | 01f1fce1-4918-1796-a118-4a57edde9aae | 5 |
| a-004 | SUCCEEDED | 01f1fce1-49a1-1727-9c6e-ea189e65ac46 | 1 |
| a-005 | SUCCEEDED | 01f1fce1-49f7-19ad-9a4e-a65a9fcf939a | 5 |
| a-006 | SUCCEEDED | 01f1fce1-4a4a-1814-b902-e6bec260dc8a | 5 |
| a-007 | SUCCEEDED | 01f1fce1-4a9b-19d2-bb4a-3339632f36ad | 2 |
| a-008 | SUCCEEDED | 01f1fce1-4ae8-1e4d-8f93-d754ffa3572a | 1 |
| a-009 | SUCCEEDED | 01f1fce1-4b36-1c9b-83ca-c2b53cc9b977 | 1 |
| a-010 | SUCCEEDED | 01f1fce1-4b85-15a1-94c9-640b7779eb25 | 5 |
| a-011 | SUCCEEDED | 01f1fce1-4bcd-1eb3-987c-5e4bc2350b4c | 1 |
| a-012 | SUCCEEDED | 01f1fce1-4c18-1a26-83ed-929275d312b9 | 3 |
| a-013 | SUCCEEDED | 01f1fce1-4c62-1619-a360-6ab2abf15417 | 3 |
| a-014 | SUCCEEDED | 01f1fce1-4cb0-1f6d-8ce1-a2f9925936ea | 3 |
| a-015 | SUCCEEDED | 01f1fce1-4cfb-155d-a10e-b68b7dfefc94 | 1 |
| a-016 | SUCCEEDED | 01f1fce1-4d48-160f-a1c9-c7b5077cbaff | 1 |
| a-017 | SUCCEEDED | 01f1fce1-4d92-1f71-8bea-e6ad50a8fc40 | 2 |
| a-018 | SUCCEEDED | 01f1fce1-4dd8-1d2a-877b-bd7e0d80979b | 1 |
| a-019 | SUCCEEDED | 01f1fce1-4e1b-1ed2-902f-a3ea198534b6 | 1 |
| a-020 | SUCCEEDED | 01f1fce1-4e65-1790-ae76-9dcead6aa537 | 1 |
| a-021 | SUCCEEDED | 01f1fce1-4eb1-1552-bd40-eb897f32b909 | 5 |
| a-022 | SUCCEEDED | 01f1fce1-4ef3-1cab-93f7-5ecfa18e049b | 1 |
| a-023 | SUCCEEDED | 01f1fce1-4f37-1a46-841f-6f0416a5bd3a | 1 |
| a-024 | SUCCEEDED | 01f1fce1-4f7d-1a14-909a-75e791e60a8e | 3 |
| a-025 | SUCCEEDED | 01f1fce1-4fc5-1925-ad48-59afd2824cf6 | 3 |
| a-026 | SUCCEEDED | 01f1fce1-5010-1c2e-acc2-9a1cef9e1524 | 5 |
| a-027 | SUCCEEDED | 01f1fce1-5060-13bc-973f-5f4aa0544cee | 1 |
| a-028 | SUCCEEDED | 01f1fce1-50a8-178d-bfa6-6fb55ac714d5 | 1 |
| a-029 | SUCCEEDED | 01f1fce1-50eb-1da0-a058-b6226a4e5746 | 1 |
| a-030 | SUCCEEDED | 01f1fce1-512d-18de-8164-4950020211fd | 5 |
| a-031 | SUCCEEDED | 01f1fce1-5172-19c5-ad99-7220b1ffedda | 9 |
| a-032 | SUCCEEDED | 01f1fce1-51b6-102b-9db0-bb25f0340303 | 3 |
| a-033 | SUCCEEDED | 01f1fce1-51fb-1a6d-b254-e87da9718a1f | 3 |
| a-034 | SUCCEEDED | 01f1fce1-523c-10d4-901f-542cb523a42a | 10 |
| a-035 | SUCCEEDED | 01f1fce1-528b-13c3-a1c5-7fd326c8537b | 3 |
| a-036 | SUCCEEDED | 01f1fce1-52d0-1048-8a8e-7d512ddf85c6 | 3 |
| a-037 | SUCCEEDED | 01f1fce1-5314-1d9c-9d05-5c605ca40191 | 10 |
| a-038 | SUCCEEDED | 01f1fce1-5366-18ce-85dd-43b7d75dbc46 | 5 |

## Coverage (`benchmark.coverage` on group_a.yml alone)

* Per view: `mv_marine_cargo_loss_ratio_claims` 22, `mv_marine_cargo_loss_ratio_claim_interest` 16 (minimum 12 each: met).
* Every measure (16 + 12 = 28) and every dimension (12 + 8 = 20) of the two group A views is tagged at least once; no unknown view, measure or dimension names.
* Type mix: breakdown 10, filter 7, simple 5, edge 5, synonym 4, time 4, ratio 3. `cross_view` is left to session 10c.
* Problems reported on this file alone are all outside group A and expected: total 38 < 100, the two group B views (`client_year_currency`, `policy`) at 0 questions with untagged measures and dimensions, cross-view share 0%, `cross_view` type unused. The wave gate checks the combined set of group_a, group_b and cross_view.

## Notes for the combined set

* Combined size needs at least 100: with 38 here, sessions 10b and 10c together need 62 or more, and cross-view questions at least 25% of the total.
* Data facts that shape answers (2026-12-21): recoveries are 0 on every row, so net incurred equals gross; only 2024 has paid to incurred below 1 (a-022 returns one row); only one claim has a non-zero general average amount; the claim interest view has a placeholder row per interest, so a-036 counts claims per interest (cargo 222, expenses 223).
