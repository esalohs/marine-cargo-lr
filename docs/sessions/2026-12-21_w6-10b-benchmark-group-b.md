# Session 10b (wave 6): Benchmark Questions, View Group B

* Run: 819822750933730. Mode: edit (allow_execute). Branch checked: Git folder on `genie-build-development` (Repos API, read-only).
* Skill: `ontology-tuning` loaded by name. SDK 0.1.9 installed from the released wheel (`%pip` with the serverless constraints failed; a plain `pip install` of the same wheel succeeded; `__version__` 0.1.9). Module constants match the skill table.

## What was done

* Group B = second half of `ontology-metric-views/metric_views/manifest.json` by name: `mv_marine_cargo_loss_ratio_client_year_currency`, `mv_marine_cargo_loss_ratio_policy`.
* Wrote `docs/tuning/benchmark/group_b.yml`: 53 single-view questions (`b-001`..`b-053`; 26 and 27 per view), tagged with type, view, every measure and dimension used (filters included), `persona:finance`. Expected SQL uses `MEASURE()` over the metric views with `${target_catalog}.${target_schema}` tokens.
* Ran every expected_sql read-only on warehouse 9b2a4bf687b0b607 (tokens rendered from `docs/registration/resolved_target.json`): 53/53 SUCCEEDED, re-run from the file as loaded by `benchmark.load_questions`. Statement ids in `docs/tuning/benchmark/group_b_notes.md`.
* Agent instructions and agent files were not read (plan 10).

## Checks

* `benchmark.load_questions(group_b.yml)`: loads 53 questions, identical to the authored set.
* `benchmark.coverage` on group_b.yml with the two group B views: both views >= 12, every measure and dimension tagged. Only combined-set problems remain (total < 100, cross-view share 0%, `cross_view` type unused), which 10a and 10c cover; the wave gate checks the combined set.
* expected_sql runs: 53/53 SUCCEEDED.

## Files

* `docs/tuning/benchmark/group_b.yml`, `docs/tuning/benchmark/group_b_notes.md`.

## Requests

* None. Note for the integrator: the combined coverage depends on 10a and 10c; 10c needs at least ~25% of the combined total as cross-view questions.
