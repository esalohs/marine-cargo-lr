# Benchmark notes: view group B (session 10b)

* Date checked: 2026-12-21. SDK `genie_ontology_modeled_knowledge_sdk` 0.1.9 (installed from the released wheel).
* Views (second half of `ontology-metric-views/metric_views/manifest.json` by name): `mv_marine_cargo_loss_ratio_client_year_currency`, `mv_marine_cargo_loss_ratio_policy`.
* File: `docs/tuning/benchmark/group_b.yml`, 53 single-view questions (ids `b-001`..`b-053`): 26 on client_year_currency, 27 on policy.
* Tokens `${target_catalog}.${target_schema}` rendered from `docs/registration/resolved_target.json` for the runs; statements run read-only on the project warehouse (`sdk_config.json` warehouse_id) with the Statement Execution API.

## Statement states

| id | state | statement_id |
|---|---|---|
| b-001 | SUCCEEDED | 01f1fce1-5743-1407-8c7f-e8504ad09254 |
| b-002 | SUCCEEDED | 01f1fce1-57a7-1d4b-89f0-cf48adca241d |
| b-003 | SUCCEEDED | 01f1fce1-57e8-1b06-8e51-6de905005ac5 |
| b-004 | SUCCEEDED | 01f1fce1-582a-15e6-988b-6ee7ea081311 |
| b-005 | SUCCEEDED | 01f1fce1-586f-1c9c-a2b1-016b4f78c9bb |
| b-006 | SUCCEEDED | 01f1fce1-58c1-1a1f-bde0-e29b2ce0b9f1 |
| b-007 | SUCCEEDED | 01f1fce1-5910-1cf8-8678-810588499411 |
| b-008 | SUCCEEDED | 01f1fce1-5959-153d-9904-b9d89dc69085 |
| b-009 | SUCCEEDED | 01f1fce1-599d-13ca-ba0a-cbe613445e96 |
| b-010 | SUCCEEDED | 01f1fce1-59e0-1ac2-b32a-f586355f7640 |
| b-011 | SUCCEEDED | 01f1fce1-5a24-1fef-80a1-58cf0b7f4b07 |
| b-012 | SUCCEEDED | 01f1fce1-5a64-1d16-9f4f-1b2d9a16dd62 |
| b-013 | SUCCEEDED | 01f1fce1-5aab-11c8-9a0d-ef77dd673830 |
| b-014 | SUCCEEDED | 01f1fce1-5aee-11c8-81c3-2da04bb3e7ae |
| b-015 | SUCCEEDED | 01f1fce1-5b33-16b1-b6c5-f4cfeebea80a |
| b-016 | SUCCEEDED | 01f1fce1-5b71-10aa-8494-b181c45444da |
| b-017 | SUCCEEDED | 01f1fce1-5bb5-1b7a-9f2d-976381e9475f |
| b-018 | SUCCEEDED | 01f1fce1-5bf4-17f0-88a2-a0c394e0e6dd |
| b-019 | SUCCEEDED | 01f1fce1-5c36-18db-86c6-d2e16e35d7dc |
| b-020 | SUCCEEDED | 01f1fce1-5c7e-1338-b951-55824ba46bfe |
| b-021 | SUCCEEDED | 01f1fce1-5cbd-1748-b792-434e4c562fd0 |
| b-022 | SUCCEEDED | 01f1fce1-5d03-1567-9b44-a6d067ee319d |
| b-023 | SUCCEEDED | 01f1fce1-5d3f-16e9-ab2f-4690a1e1fe4d |
| b-024 | SUCCEEDED | 01f1fce1-5d82-118f-968a-9165345b6510 |
| b-025 | SUCCEEDED | 01f1fce1-5dc4-1db9-b724-176f1899dbf8 |
| b-026 | SUCCEEDED | 01f1fce1-5e09-104d-a940-8005cc225c1e |
| b-027 | SUCCEEDED | 01f1fce1-5e46-12a0-a64e-ab5ac6cd996f |
| b-028 | SUCCEEDED | 01f1fce1-5e87-1880-9bb4-8e3813451dcf |
| b-029 | SUCCEEDED | 01f1fce1-5ecd-1643-af58-baba6962dc5b |
| b-030 | SUCCEEDED | 01f1fce1-5f0e-1145-9420-87d15c91d488 |
| b-031 | SUCCEEDED | 01f1fce1-5f4e-1237-9dcf-0415e17257e7 |
| b-032 | SUCCEEDED | 01f1fce1-5f90-1044-8669-5ddb6035dd30 |
| b-033 | SUCCEEDED | 01f1fce1-5fd7-15fc-bc57-68e1181ad918 |
| b-034 | SUCCEEDED | 01f1fce1-601d-1b6e-b45a-431b7bf82a5e |
| b-035 | SUCCEEDED | 01f1fce1-6061-16b0-aea7-14a69c4077ca |
| b-036 | SUCCEEDED | 01f1fce1-60a6-18f0-8f08-e658e2cca14a |
| b-037 | SUCCEEDED | 01f1fce1-60f4-12ae-9c39-9a90cc363e5b |
| b-038 | SUCCEEDED | 01f1fce1-6137-1141-9e2a-df6bc0631174 |
| b-039 | SUCCEEDED | 01f1fce1-617b-174d-af6f-cbf2a10a9aff |
| b-040 | SUCCEEDED | 01f1fce1-61c6-1d73-99e7-609f23d066cf |
| b-041 | SUCCEEDED | 01f1fce1-620c-1508-84c3-e12de5971fd9 |
| b-042 | SUCCEEDED | 01f1fce1-624b-1da8-a9cf-460444092a47 |
| b-043 | SUCCEEDED | 01f1fce1-628e-1d37-adc1-137257b3b0b2 |
| b-044 | SUCCEEDED | 01f1fce1-62d3-1fc3-9a9f-2e8ff78e25fa |
| b-045 | SUCCEEDED | 01f1fce1-631c-1d54-a6cf-ad6f510708cc |
| b-046 | SUCCEEDED | 01f1fce1-6369-1f4b-8f65-848b7e7370d2 |
| b-047 | SUCCEEDED | 01f1fce1-63af-1670-a964-4b649da08370 |
| b-048 | SUCCEEDED | 01f1fce1-63ec-1655-abdb-d5016810a1a3 |
| b-049 | SUCCEEDED | 01f1fce1-6431-1d8c-b53b-99b21eba293a |
| b-050 | SUCCEEDED | 01f1fce1-6470-1d8e-af7e-27935ae009e2 |
| b-051 | SUCCEEDED | 01f1fce1-64ae-1462-9656-14b36d126e8c |
| b-052 | SUCCEEDED | 01f1fce1-64f1-19a9-ac7e-c11d84fdafb7 |
| b-053 | SUCCEEDED | 01f1fce1-6536-1007-8957-11e42337d730 |

53 of 53 SUCCEEDED (statements re-run from the file as loaded by `benchmark.load_questions`).

## Coverage on this file only (`benchmark.coverage`)

* per view: client_year_currency 26, policy 27 (minimum 12 each: met).
* Every measure and every dimension of both views is tagged at least once (no zero counts).
* Type mix: breakdown 11, filter 11, ratio 7, simple 6, synonym 6, time 6, edge 6.
* Remaining problems are combined-set checks, expected for one group file: `53 questions; need at least 100`, `cross-view share 0.0%`, `question types not used: cross_view`. These are covered by 10a (group A) and 10c (cross-view); the wave gate checks the combined set.

## Data notes for reviewers

* Recoveries are 0 in the source, so net equals gross (b-004, b-017, b-032 return zero / equal values by design).
* b-050 (severity on policies without claims) returns NULL by design (NULLIF on a zero claim count).
* Original-currency measures are only asked grouped or filtered by Original Currency.
