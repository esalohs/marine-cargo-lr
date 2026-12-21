# Session 06 (wave 3): Metric View Registration & Smoke Tests

Run 819822750933730, 2026-12-21. Mode edit with allow_deploy/allow_execute. Git folder on `genie-build-development` (63396af, clean), checked read-only. No Git commands.

## Done
* `bundle validate --strict --target dev` in ontology-metric-views/: Validation OK.
* `bundle deploy --target dev`: created `jobs.register_metric_views` (job id 185259594173490). Source-linked deployment.
* `bundle run register_metric_views --target dev`: run 206144569303037, TERMINATED SUCCESS (01:13:07-01:15:28 UTC). All tasks SUCCESS: 4/4 views registered, smoke_test 4/4 passed, cardinality_test 0 joins checked, 0 failed.
* Wrote docs/registration/registration_results.md and docs/registration/resolved_target.json (from bundle summary).

## Checks
* information_schema check: 4 METRIC_VIEW objects in the target schema, altered during the run.
* manifest.json has 4 entries, and they match the 4 registered names.
* SDK: installed wheel 0.1.9 from the job environment; no vendored copy in the bundle.

## Problems / decisions
* None. No YAML defects. ensure_schema reused the existing published schema (created=false).
* resolved_target.json was written from the `bundle summary` values instead of `python -m ...targets resolve`, with the same fields and source (`bundle_summary`).

## Assets
* Job `[dev ethan_lee] register_metric_views` (185259594173490), bundle marine_cargo_lr-ontology-metric-views (dev).
* 4 metric views (re)registered in the dev target schema.

## Requests
* None.
