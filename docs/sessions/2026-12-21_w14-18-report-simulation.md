# Session 18: Independent Report Simulation

Wave 14, build run 819822750933730, 2026-12-21. Mode: edit + execute (read-only SQL).

## What was done

1. **Personas written** (docs/evaluation/personas.md): 4 report personas (CUO portfolio review, client relationship manager, claims operations, finance/currency), 8 turns each = 32 turns total.
2. **Ground-truth SQL** written in docs/evaluation/ground_truth/ (5 files: 00_base_views.sql + r1-r4), all over the original source tables in crb_we_di_dev (not the metric views or published tables). All 32 queries ran SUCCEEDED on warehouse 9b2a4bf687b0b607. File write time 2026-12-21T06:50:17Z, before any report conversation.
3. **Reports run** as 4 Genie conversations on space 01f1fcdf47231666aac1d6c9886a8b73 ([dev ethan_lee] Marine Cargo Loss Ratio Agent), one conversation per report, turns asked in order.
4. **Grading**: each turn graded against its ground-truth query result. 30 pass, 0 partial, 2 fail. Per-report: r1 100%, r2 100%, r3 87.5%, r4 87.5%. **Overall 93.8%** (above 80% target).
5. **Results** written to docs/evaluation/report_simulation_results.md with per-turn grades, failure analysis, and conversation IDs.

## Failures

| Turn | Question | Category | Root cause |
|---|---|---|---|
| r3_t07 | Average days from accident to close for closed claims | missing_column | accident_date and close_date are not exposed in the published tables or metric views; the agent correctly said it cannot answer |
| r4_t08 | Paid loss ratio overall | agent_capability | Paid amounts and premium are both available in the metric views, but the agent did not attempt the division; it stated the ratio was unavailable |

## Backlog items (not gated)

* Add accident_date and close_date to claim_financials or a new claim-detail view so claims operations duration questions can be answered.
* Add a paid_loss_ratio measure to the policy_loss_ratio metric view, or improve agent instructions so the agent computes paid / premium when asked.

## Independence declaration

No files under docs/tuning/ were read. No agent instructions or .geniespace.json files were read. Ground-truth SQL was written and run before the first report conversation started. The grading compared Genie query results to the ground-truth query results, not to any tuning benchmark.

## Files changed

* docs/evaluation/personas.md (created)
* docs/evaluation/ground_truth/00_base_views.sql (created)
* docs/evaluation/ground_truth/r1_portfolio_cuo.sql (created)
* docs/evaluation/ground_truth/r2_client_manager.sql (created)
* docs/evaluation/ground_truth/r3_claims_operations.sql (created)
* docs/evaluation/ground_truth/r4_finance_currency.sql (created)
* docs/evaluation/report_simulation_results.md (created)

## Checks

| Check | Result |
|---|---|
| All 32 ground-truth queries SUCCEEDED | pass |
| All ground-truth files written before report conversations | pass |
| 4 reports, 8 turns each, one conversation per report | pass |
| Overall score >= 80% | pass (93.8%) |
