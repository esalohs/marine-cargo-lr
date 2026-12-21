# Session 10a (wave 6): Benchmark Questions, View Group A

* Run: 819822750933730, branch `genie-build-development` (Git folder checked read-only, head 3b02f81), continuation 0, mode `edit` with `allow_execute`.
* Skill: `ontology-tuning` (Genie Code user skill, loaded by name). SDK wheel 0.1.9 installed from the release volume (`__version__` 0.1.9).

## Work

* Group A = first half of `ontology-metric-views/metric_views/manifest.json` by name: `mv_marine_cargo_loss_ratio_claim_interest`, `mv_marine_cargo_loss_ratio_claims`.
* Wrote `docs/tuning/benchmark/group_a.yml`: 38 single-view questions (`a-001` to `a-038`), 22 on claims and 16 on claim interest, tagged per `benchmark.Question` (`type:`, `view:`, view-qualified `measure:` and `dimension:` tags). Expected SQL uses `MEASURE()` over `${target_catalog}.${target_schema}.<view>`.
* Wrote `docs/tuning/benchmark/group_a_notes.md`: statement id and state per question, coverage result, notes for the combined set.
* Agent instructions were not read (plan 10).

## Checks

* Every expected_sql, rendered with `docs/registration/resolved_target.json`, ran read-only on warehouse 9b2a4bf687b0b607: 38/38 SUCCEEDED (re-run from the written file).
* The written file loads with `benchmark.load_questions` and is identical to the validated set.
* `benchmark.coverage` on group_a.yml: both group A views at 12 or more (22, 16); all 28 measures and 20 dimensions of the group A views tagged; no unknown names. The remaining problems are outside this session's scope (total under 100, group B views at 0, cross-view share 0%): the wave gate checks the combined set.

## Decisions

* a-022 first asked for years with paid to incurred below 50%, which returned no rows; changed to below 100% (returns 2024) so the expectation is not empty.

## For sessions 10b / 10c

* The combined set needs 62 or more questions from 10b and 10c together to reach 100, with cross-view questions at least 25% of the total.
* Data facts: recoveries are 0 everywhere (net = gross), only one claim has non-zero general average, only 2024 has paid to incurred below 1.

## Requests

None.
