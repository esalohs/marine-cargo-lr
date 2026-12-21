# Session 17 (wave 13): Tuning Iteration 6 (conditional) and Tuning Summary

* Branch check: Git folder (Repos API, read-only) on `genie-build-development`, head b40bdc6.
* Installed SDK wheel 0.1.9 from /Volumes/crb_we_wtw_agentic_de_dev/ontology_sdk/sdk_wheels/releases/0.1.9 (copied to /tmp first). Module constants match the ontology-tuning skill table.
* `benchmark.asymptote(accuracy_history.json)` returned reached=true: 4 fix iterations, last deltas 2.63 / 1.75 pp < threshold 3.63 pp, holdout gap 0.0 pp, exhausted=false. Same as sessions 15 and 16.
* Per scope: wrote `docs/tuning/iterations/06.md` recording 'converged at iteration 4' with the asymptote output. No metric view, glossary, page or agent edits; no deploys, no job runs, no evaluation; `tuning_plan_06.md` never existed (convergence after iteration 4).
* Wrote `docs/tuning/tuning_summary.md`: accuracy curve (tuning and holdout, iterations 0-6), changes by ladder step 1-10 with reverts, agent-layer changes with their exhaustion records, the 21 remaining tuning-split failures (ids mapped from iterations/04.md question text via `benchmark.load_question_set`; all tuning split, 17 cross-view) with category, steps tried and recommended next fix, and benchmark defects (none).
* Findings for the owner / Gate 3: the baseline per-split numbers are unreliable (session 11 split-mapping bug, see tuning_plan_02.md). Plan 02 step 6 (Expenses Incurred / Cargo Incurred measures) was proposed but never applied; steps 6/7 (right-grain measures or a published cross-view table) are the recommended next lever for the persistent cross-view failures. Holdout was read as numbers only.
* Checks: asymptote pass; iteration_06 pass; tuning_summary pass; mv_first pass (no agent change this iteration; earlier agent changes have exhaustion records in plans 02-04); `bundle validate --strict --target dev` OK for ontology-metric-views and ontology-genie-agents; register_metric_views run skipped (no YAML changed).

Files: docs/tuning/iterations/06.md, docs/tuning/tuning_summary.md. Assets: none.
