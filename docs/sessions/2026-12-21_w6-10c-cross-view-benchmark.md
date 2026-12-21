# Session 10c (wave 6): Benchmark Questions, Cross-View

Date: 2026-12-21. Run 819822750933730 (job 1122633073975402). Mode: edit. Branch genie-build-development at HEAD 3b02f81ab0883bdd556427462eb0144b60f128d1. Continuation 0.

## What was done

* Wrote `docs/tuning/benchmark/cross_view.yml` with 62 questions, ids x-001 to x-062. All 62 need two or more metric views: 61 are tagged `type:cross_view` and 1 is tagged `type:filter`. Measures and dimensions are tagged qualified (`<mv>.<name>`).
* Expected SQL uses tokenized `${target_catalog}.${target_schema}`. Each view is aggregated with `MEASURE()` in its own CTE, then the CTEs are joined on shared dimensions (Underwriting Year, Client Party ID, Policy Number, Broker Claim Number, Original Currency). No view-to-view join happens at source grain, and premium never fans out against claims.
* Ran every expected_sql read-only on warehouse 9b2a4bf687b0b607: 62 of 62 SUCCEEDED with non-empty results. Each one also succeeded on serverless spark.sql.
* Ran `benchmark.coverage` (SDK 0.1.9) on this file: per_view claim_interest 24, claims 41, client_year_currency 20, policy 42. Every measure and dimension of all 4 views is tagged at least once, and cross_view_share is 1.0. Results are in `docs/tuning/benchmark/cross_view_notes.md`.

## Open items for the wave gate

* Coverage on this file alone reports fewer than 100 questions and missing types (simple, breakdown, time, ratio, synonym, edge). Both are combined-set gates that 10a and 10b are expected to meet. 62 cross-view questions keep the combined share at 25% or more for a combined total of up to 248.

## Assumptions

* The UC skill could not be loaded, so the bundle fallback SKILL.md was followed.
* `kpi:` tags are informational. The coverage function accepted them.
* No `split` was set and no `expected_answer` was given. Expected results come from expected_sql.
