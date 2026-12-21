# Session 12 — Wave 8: Tuning Iteration 1 (MV-First)

**Run ID:** 819822750933730  
**Session:** 12  
**Wave:** 8  
**Mode:** edit (allow_execute, allow_deploy)  
**Branch:** genie-build-development  
**Status:** pass

## Summary

Applied tuning plan 01 (MV-layer steps only: comments, synonyms, join guidance). Metric view YAML changes on all 4 views, deployed and registered. Re-evaluated with eval run `01f1fcece9d91c3e9376f86b44d7a464`. Overall accuracy rose from 110/153 (71.9%) to 120/153 (78.4%). Tuning split: 88/114 (77.2%). Holdout (numbers only): 32/39 (82.1%). Wrote `iterations/01.md` and `tuning_plan_02.md`.

Of the 27 questions plan 01 targeted (using session 11's wrong split mapping), 11 now pass. 13 persistent failures remain in the tuning split, plus 13 new failures (mostly cross-view join questions that the MV comments did not fix).

## Finding: session 11 split-mapping bug

Session 11 mapped question IDs to splits using a sorted-zip of two independent lists instead of `benchmark.benchmark_id(q.id)`. This misassigned 60 of 153 questions. Plan 01 therefore triaged 6 questions whose true split is holdout (a-026, x-053, x-017, a-005, x-045, a-019). The iteration 1 MV changes touch topics relevant to those 6, so the holdout is partly exposed. This cannot be undone. From iteration 1 onward the correct mapping (`benchmark.assign_splits`) is used. Baseline per-split accuracy numbers are unreliable; overall accuracy is comparable.

## Completed tasks

1. **SDK 0.1.9 installed** — wheel from `/Volumes/crb_we_wtw_agentic_de_dev/ontology_sdk/sdk_wheels/releases/0.1.9/`. Benchmark constants match the skill table.
2. **MV YAML edits** — Applied plan 01 steps 1 (comments), 2 (synonyms) and 7 (join guidance) on all 4 metric views:
   - claims: view comment (aggregate+join), Client Party ID key, Client Name not-key, Policy Number join-key, Has GA cross-reference, Paid to Incurred Ratio synonyms.
   - claim_interest: view comment (aggregate+join), Client Party ID key, Client Name not-key, Interest exact filter values, Paid Indemnity synonyms, Paid Fees synonyms, General Average Share of Incurred comment+synonyms.
   - client_year_currency: Client Party ID key, Client Name not-key, Claim Count (per Currency) comment+synonyms.
   - policy: view comment (paid/outstanding not here, aggregate+join), Client Party ID key+FILTER(NULL), Client Name not-key, Has GA policy-level flag.
3. **Validation** — `gos-validate-mv` exits 0 (4 files, 0 errors). `benchmark coverage` passes (153 questions). Manifest unchanged. `bundle validate --strict --target dev` passes.
4. **Deploy and register** — `bundle deploy --target dev` (source-linked, 0 resources changed). `register_metric_views` job 185259594173490 run 630514665653055 SUCCESS. Confirmed new comments in UC (e.g. 'share of incurred from general average' and 'adjuster fees' present).
5. **Evaluation** — `benchmark.run_eval` on space `01f1fcdf47231666aac1d6c9886a8b73`, eval run `01f1fcece9d91c3e9376f86b44d7a464`, started 2026-12-21T03:16:28Z. 153 questions, 151 SQL generated, 151 SQL succeeded, 0 errors, 0 unit_mismatch, 0 needs_review.
6. **Scoring** — Scored with the correct split mapping (`splits_file` = `benchmark.assign_splits`). Tuning 88/114 (77.2%), holdout 32/39 (82.1%). History entry appended to `accuracy_history.json`.
7. **Iteration file** — `docs/tuning/iterations/01.md` written by `benchmark.write_iteration_md`. Lists 26 tuning-split failures.
8. **Plan 01 marked applied** — Each action in `tuning_plan_01.md` annotated with outcome and true question IDs. Step 9 (agent instructions) deferred to plan 02 per MV-first rule.
9. **Tuning plan 02** — `docs/tuning/tuning_plan_02.md` written. 26 failures classified. Proposes step 1 refinements (5), step 6 new measures (2: Expenses Incurred, Cargo Incurred), step 8 glossary (3: paid loss ratio, outstanding/premium, indemnity/premium), and step 9 agent instruction for the cross-view join pattern (16).

## Accuracy curve

| Iteration | Tuning | Holdout | Overall | Delta (overall pp) |
|---|---|---|---|---|
| 0 (baseline) | 87/114 (76.3%)* | 23/39 (59.0%)* | 110/153 (71.9%) | — |
| 1 | 88/114 (77.2%) | 32/39 (82.1%) | 120/153 (78.4%) | +6.5 |

*Baseline per-split numbers used the wrong mapping; overall is reliable.

## Files changed

- `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claims.yml` (updated)
- `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claim_interest.yml` (updated)
- `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_client_year_currency.yml` (updated)
- `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_policy.yml` (updated)
- `docs/tuning/accuracy_history.json` (updated — iteration 1 entry)
- `docs/tuning/iterations/01.md` (created)
- `docs/tuning/tuning_plan_01.md` (updated — marked applied)
- `docs/tuning/tuning_plan_02.md` (created)

## Assets changed

- bundle:ontology-metric-views (dev target): deployed (source-linked)
- register_metric_views job 185259594173490 run 630514665653055 SUCCESS
- Registered metric views: mv_marine_cargo_loss_ratio_claims, mv_marine_cargo_loss_ratio_claim_interest, mv_marine_cargo_loss_ratio_client_year_currency, mv_marine_cargo_loss_ratio_policy

## Checks

| Check | Result |
|---|---|
| mv_yaml validate | pass (4 files, 0 errors) |
| benchmark coverage | pass (153 questions) |
| bundle validate --strict | pass |
| bundle deploy | pass (source-linked) |
| register_metric_views | pass (run 630514665653055 SUCCESS) |
| iteration_01 | pass (eval run 01f1fcece9d91c3e9376f86b44d7a464; 88/114 tuning, 32/39 holdout) |
| next_plan | pass (tuning_plan_02.md written) |
| mv_first | pass (only MV steps applied; agent instructions deferred) |

## Requests

None.

## Assumptions

- The correct split mapping is `benchmark.assign_splits(qs)` keyed by original question ID (`a-001` etc.), matching the `splits.json` file session 11 wrote. Session 11's sorted-zip mapping was wrong for the eval-run scoring (which uses original IDs), but `splits.json` itself is correct (it was written by `assign_splits`).
