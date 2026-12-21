# Session 13 — Wave 9: Tuning Iteration 2 (MV-First)

**Run ID:** 819822750933730  
**Session:** 13  
**Wave:** 9  
**Mode:** edit (allow_execute, allow_deploy)  
**Branch:** genie-build-development  
**Status:** pass

## Summary

Applied tuning plan 02 (MV steps 1/8, agent step 9; step 6 reverted). Metric view YAML changes on 3 views (claim_interest, client_year_currency, policy), deployed and registered. 3 glossary terms created/updated as UC Pages. 3 agent text instructions added (cross-view CTE join, ORDER BY+LIMIT, null-result queries). Re-evaluated with eval run `01f1fcf4936313c1bd787592cc907ae6`. Overall accuracy rose from 120/153 (78.4%) to 121/153 (79.1%). Tuning split: 88/114 (77.2%, unchanged). Holdout (numbers only): 33/39 (84.6%, +1). Wrote `iterations/02.md` and `tuning_plan_03.md`.

6 questions fixed (b-020, b-035, b-046, b-050, x-009, x-042). 6 questions regressed (a-018, a-024, a-034 from overbroad MV comment; x-031, x-047, x-054 from too-strict CTE instruction). 20 persistent cross-view failures. Net tuning change: 0. Plan 03 proposes narrowing the comment and softening the instruction to fix regressions, then step 10 example SQL if persistent failures remain.

## Finding: step 6 (new measures) blocked by frozen benchmark

Plan 02 proposed Expenses Incurred (USD) and Cargo Incurred (USD) on claim_interest. Adding them passes `mv_yaml validate` but fails `benchmark coverage` because the frozen benchmark has no questions tagged with these measures. Since the benchmark cannot be changed during tuning, the measures were reverted. The existing Gross Incurred Loss (USD) FILTER (WHERE Interest = 'expenses') comment provides the same guidance without a new measure name. Recorded as step 6 reverted in plan 02.

## Finding: Genie API limits text_instructions to one item

The agent file had 4 separate `text_instructions` entries. `bundle deploy` rejected them: "instructions.text_instructions must contain at most one item (400 INVALID_PARAMETER_VALUE)". Merged all instructions into a single entry with 5 content lines.

## Completed tasks

1. **SDK 0.1.9 installed** — wheel from `/Volumes/crb_we_wtw_agentic_de_dev/ontology_sdk/sdk_wheels/releases/0.1.9/`.
2. **MV YAML edits** — Step 1 comments on claim_interest (Gross Incurred Loss expenses/cargo filter guidance, Paid Indemnity/Paid Fees Original Currency cross-view note), client_year_currency (Claim Count per Currency year-level note, Recoveries year-level note), policy (Claim Severity prefer policy-grain note). Step 6 reverted (benchmark coverage). `mv_yaml validate` 0 errors, `benchmark coverage` ok (153 questions).
3. **Glossary and UC Pages** — Step 8: created `docs/semantics/outstanding_reserves_to_premium_ratio.md` and `docs/semantics/indemnity_share_of_premium.md`, updated `docs/semantics/paid_loss_ratio.md` with cross-view calculation note. Upserted 31 terms: 2 created (page ids 2a130dd9, 7a0c0cdc), 1 updated (5b724545), 28 unchanged.
4. **Deploy and register metric views** — `bundle validate --strict --target dev` ok. `bundle deploy --target dev` (source-linked, 0 resources changed). `register_metric_views` job 185259594173490 run 384104510357633 SUCCESS. All 4 views registered, smoke_test 4/4.
5. **Agent instructions** — Step 9: added 3 text instructions (cross-view CTE join pattern, ORDER BY+LIMIT for top-N, run query even if null/zero). Merged into 1 `text_instructions` item with 5 content lines. Rendered with `geniespace.render_dir`, `validate_space` returned [], `check_identifiers` all resolve.
6. **Deploy agents** — `bundle validate --strict --target dev` ok. `bundle deploy --target dev`: 1 changed (marine_cargo_loss_ratio_agent).
7. **Evaluation** — `benchmark.run_eval` on space `01f1fcdf47231666aac1d6c9886a8b73`, eval run `01f1fcf4936313c1bd787592cc907ae6`, started 2026-12-21T04:42:00Z. 153 questions, 152 SQL generated, 152 SQL succeeded, 0 errors, 0 unit_mismatch, 0 needs_review.
8. **Scoring** — Scored with `benchmark.benchmark_id` mapping to `splits.json`. Tuning 88/114 (77.2%), holdout 33/39 (84.6%). History entry appended to `accuracy_history.json`.
9. **Iteration file** — `docs/tuning/iterations/02.md` written.
10. **Plan 02 marked applied** — Each action annotated with outcome.
11. **Tuning plan 03** — `docs/tuning/tuning_plan_03.md` written. 26 failures classified. Proposes reverting overbroad comment (step 1), softening CTE instruction (step 9), and example SQL (step 10) if failures persist.

## Accuracy curve

| Iteration | Tuning | Holdout | Overall | Delta (overall pp) |
|---|---|---|---|---|
| 0 (baseline) | 87/114 (76.3%)* | 23/39 (59.0%)* | 110/153 (71.9%) | — |
| 1 | 88/114 (77.2%) | 32/39 (82.1%) | 120/153 (78.4%) | +6.5 |
| 2 | 88/114 (77.2%) | 33/39 (84.6%) | 121/153 (79.1%) | +0.7 |

*Baseline per-split numbers used the wrong mapping; overall is reliable.

## Files changed

- `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claim_interest.yml` (updated)
- `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_client_year_currency.yml` (updated)
- `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_policy.yml` (updated)
- `ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json` (updated)
- `docs/semantics/paid_loss_ratio.md` (updated)
- `docs/semantics/outstanding_reserves_to_premium_ratio.md` (created)
- `docs/semantics/indemnity_share_of_premium.md` (created)
- `docs/pages/pages_results.md` (updated)
- `docs/tuning/accuracy_history.json` (updated — iteration 2 entry)
- `docs/tuning/iterations/02.md` (created)
- `docs/tuning/tuning_plan_02.md` (updated — marked applied)
- `docs/tuning/tuning_plan_03.md` (created)

## Assets changed

- bundle:ontology-metric-views (dev target): deployed (source-linked)
- register_metric_views job 185259594173490 run 384104510357633 SUCCESS
- Registered metric views: mv_marine_cargo_loss_ratio_claims, mv_marine_cargo_loss_ratio_claim_interest, mv_marine_cargo_loss_ratio_client_year_currency, mv_marine_cargo_loss_ratio_policy
- bundle:ontology-genie-agents (dev target): deployed, 1 changed (marine_cargo_loss_ratio_agent)
- UC Pages: 2a130dd9 (Indemnity Share of Premium, created), 7a0c0cdc (Outstanding Reserves to Premium Ratio, created), 5b724545 (Paid Loss Ratio, updated), all DRAFT

## Checks

| Check | Result |
|---|---|
| mv_yaml validate | pass (4 files, 0 errors) |
| benchmark coverage | pass (153 questions) |
| bundle validate --strict (ontology-metric-views) | pass |
| bundle deploy (ontology-metric-views) | pass (source-linked) |
| register_metric_views | pass (run 384104510357633 SUCCESS) |
| geniespace render + validate_space + check_identifiers | pass (0 errors, all resolve) |
| bundle validate --strict (ontology-genie-agents) | pass |
| bundle deploy (ontology-genie-agents) | pass (1 changed) |
| iteration_02 | pass (eval run 01f1fcf4936313c1bd787592cc907ae6; 88/114 tuning, 33/39 holdout) |
| next_plan | pass (tuning_plan_03.md written) |
| mv_first | pass (MV steps 1/8 and agent step 9 all have exhaustion records from iteration 1) |

## Requests

None.

## Assumptions

- Step 6 (new measures) cannot be applied without matching benchmark questions, and the benchmark is frozen during tuning. The existing Interest filter guidance on Gross Incurred Loss (USD) is a sufficient workaround.
- The `text_instructions` one-item limit is a Genie API constraint, not a Genie space schema constraint. Future API versions may allow multiple items.
