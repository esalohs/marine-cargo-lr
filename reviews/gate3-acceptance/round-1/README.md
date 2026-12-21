# Gate 3 acceptance review, round 1: marine_cargo_loss_ratio

Build run 819822750933730, written by session 27 (wave a1) on 2026-12-21 from `docs/tuning/`, `docs/evaluation/`, `docs/registration/`, `docs/pages/`, `docs/deployment/` and `reviews/decisions.yaml`. No earlier `reviews/gate3-acceptance` round existed. Answer the questions in `questions.yaml`, fill in `sign_off`, commit and push, then continue the build.

## About these scores

All scores below come from the development build on `crb_we_di_dev` source data (development / test data) and the `[dev ethan_lee]` Genie Agent. They are build checks that the semantic layer and agent behave as designed, not client results. Accuracy targets were recorded, not gated.

Caveat: the baseline (iteration 0) tuning and holdout split numbers are unreliable. Session 11 mapped question ids to splits incorrectly (60 of 153 questions carried the wrong split label); from iteration 1 the correct mapping is used. Overall accuracy is comparable across all iterations (`docs/tuning/tuning_summary.md`, `docs/tuning/tuning_plan_02.md`).

## Assets built

| Layer | What | Where recorded |
|---|---|---|
| Pipeline | Lakeflow Spark Declarative Pipeline `marine_cargo_lr_pipeline` (dev): 7 transform tables, 4 published tables (claim_financials, claims_by_client_year_currency, claim_interest_financials, policy_loss_ratio) | `docs/design/pipeline_design.md`, `reviews/gate2-data/round-1/` |
| Reconciliation | Control `client_incurred_claims`: 220 of 220 keys matched, max difference 0.00 (accepted at Gate 2) | `docs/reconciliation/results.md` |
| Metric views | 4 registered metric views on the published tables: `mv_marine_cargo_loss_ratio_claims` (28 columns), `_claim_interest` (20), `_client_year_currency` (15), `_policy` (20); register_metric_views run 206144569303037 SUCCESS, smoke test 4/4 | `docs/registration/registration_results.md` |
| UC Pages | 31 glossary pages (29 at wave 4, 2 added and 1 updated in tuning iteration 2), all DRAFT, in Discover domain `marine-cargo-lr`. Asset links to the metric views were not added (SDK 0.1.9 has no link function) | `docs/pages/pages_results.md` |
| Genie Agent | 1 agent, `[dev ethan_lee] Marine Cargo Loss Ratio Agent` (space 01f1fcdf47231666aac1d6c9886a8b73) over the 4 metric views; final agent layer 3 text instructions and 3 example SQL, each with an exhaustion record | `docs/deployment/deployment_results.md`, `docs/tuning/tuning_summary.md` |

## Benchmark score per iteration

153 benchmark questions (114 tuning, 39 holdout). Stop rule (`benchmark.asymptote`) reached at iteration 4: last deltas 2.63 and 1.75 pp, below the 3.63 pp threshold; holdout gap 0.0 pp. Iterations 5 and 6 recorded `converged at iteration 4` and changed nothing.

| Iteration | Tuning accuracy | Holdout accuracy | Overall |
|---|---|---|---|
| 0 baseline | 76.3% (87/114) | 59.0% (23/39) | 110/153 |
| 1 | 77.2% (88/114) | 82.1% (32/39) | 120/153 |
| 2 | 77.2% (88/114) | 84.6% (33/39) | 121/153 |
| 3 | 79.8% (91/114) | 82.1% (32/39) | 123/153 |
| 4 (final) | 81.6% (93/114) | 94.9% (37/39) | 130/153 (85.0%) |

Changes by ladder step: metric view comments and synonyms (steps 1-2, iterations 1-3), join-key and aggregation guidance in view comments (step 7, iteration 1), glossary and UC Pages (step 8, iteration 2), agent instructions (step 9, iterations 2-3, one softened in 3), agent example SQL (step 10, iteration 4). Step 6 (new measures Expenses Incurred (USD), Cargo Incurred (USD)) was proposed in tuning plan 02 but never applied.

## Remaining failures by class

21 tuning-split questions fail at iteration 4, 17 of them cross-view. Holdout failures (2) are counted but were not read or triaged.

| Class | Count | Question ids | Gate 3 question |
|---|---|---|---|
| Ambiguity (alone or with a join issue) | 5 | x-019, x-040, x-055, a-034, b-020 | one `choice` each |
| Benchmark defect | 0 | none | `benchmark_defects` (finding) |
| Join issue (two views at different grains) | 13 | x-002, x-003, x-004, x-012, x-015, x-020, x-029, x-030, x-032, x-042, x-048, x-050, x-056 | `remaining_join_failures` (finding) |
| Filter / edge | 3 | x-028, a-037, b-036 | `remaining_join_failures` (finding) |

### Ambiguity x-019

Question: "Compare average claim size by underwriting year as computed from the claim detail and from the policy figures." Views: claims + policy. Two Claim Severity measures exist (per claim on the claims view, policy-grain on the policy view) and the agent did not return both the way the benchmark expects. Steps tried: 1 (iteration 2, Claim Severity note), 9 (iterations 2-3). Recommended next fix: state in both Claim Severity comments how they differ; possible benchmark review.

### Ambiguity x-040

Question: "Show recoveries in dollars from the client totals by year next to the loss ratio net of recoveries." Views: client_year_currency + policy. The agent adds a client breakdown that the benchmark answer does not have. Steps tried: 1 (iterations 1-2), 9 (iterations 2-3). Recoveries are 0 in the source (accepted at Gate 1), so net equals gross. Recommended next fix: tighten the Recoveries (USD) comment, or accept extra columns in grading.

### Ambiguity x-055

Cross-view question on expenses as a share of premium by year (claim_interest + policy). "Expenses" can be read as the Expenses interest (claims-handling expense incurred) or as Paid Fees (adjuster and surveyor fees); the agent and benchmark disagree. Steps tried: 1 (iterations 1-3), 9 (iteration 2), 10 (iteration 4); step 6 proposed, not applied. Recommended next fix: an Expenses Incurred (USD) measure (step 6).

### Ambiguity a-034

Question: "Which ten clients have the most general average incurred in USD?" View: claim_interest. Which columns the top-10 list returns for general average incurred is ambiguous; regressed in iteration 2, iteration 3 reverted the comment change. Only one claim has non-zero general average (91,000 USD), so the ranking is mostly ties at 0. Recommended next fix: a General Average Incurred (USD) measure (step 6).

### Ambiguity b-020

Question: "How many claim records per currency are there in each underwriting year?" View: client_year_currency. The agent breaks the count down by Original Currency; the benchmark expects the `Claim Count (per Currency)` measure by underwriting year only (it passed in iteration 2). The question wording supports the agent's reading. Recommended next fix: display_name or comment on Claim Count (per Currency), or reword the benchmark.

## Benchmark defects

None were recorded in iterations 1-4, and the benchmark was not edited after the baseline (`docs/tuning/tuning_summary.md`, Benchmark defects reported).

## Join and filter failures

The 16 remaining join-issue and filter/edge failures are mostly one structural problem: two metric views at different grains (policy vs claim or claim interest) combined in one answer. Metric view ladder steps 1, 2, 5 and 7 (as comments), glossary step 8 and agent steps 9-10 were tried. What is left is step 6/7: new right-grain measures (for example Paid Loss, Outstanding Loss Reserve, Paid Indemnity or GA incurred at policy grain) or a published cross-view table. These were proposed but not applied in this build. b-036 (Prairie Grain Co loss ratio by year) is a new failure in iteration 4 whose SQL did not succeed; the recommended fix is a Client Name comment and synonyms with exact-match guidance. x-042 regressed in iteration 3 after the agent instruction was softened.

## Report simulation

Session 18 ran 4 personas x 8 turns in one Genie conversation each, graded against ground-truth SQL over the source tables (written before the conversations; no tuning files read): 30 pass, 0 partial, 2 fail, overall 93.8% (target 80%, not gated).

| Report | Persona | Score |
|---|---|---|
| r1 | Chief Underwriting Officer | 100% (8/8) |
| r2 | Client Relationship Manager | 100% (8/8) |
| r3 | Claims Operations Manager | 87.5% (7/8) |
| r4 | Finance Analyst | 87.5% (7/8) |

### Report failure r3_t07

"What is the average number of days from accident date to close date for closed claims?" Ground truth 90.3 days. The agent returned no query and said accident_date and close_date are not in the metric views. Cause: those columns are in source `loss_claims` but were not carried into the published tables or metric views (missing column). Fix: add accident_date and close_date to `claim_financials` and the claims metric view (or a claim-detail view).

### Report failure r4_t08

"What is the paid loss ratio overall?" Ground truth 0.185. The agent returned no query and said the paid loss ratio is not available, although paid amounts and premium are both in the metric views (agent capability). Fix: add a Paid Loss Ratio measure to the policy metric view (step 6), or an agent example. The Paid Loss Ratio glossary page already describes the cross-view calculation.

## Earlier gate answers

Gate 1 (design, round 1, approved 2026-12-20) and Gate 2 (data, round 1, approved 2026-12-20) answers that shaped the result (`reviews/decisions.yaml`):

* `source_table_scope`: 7 source tables in `crb_we_di_dev` included, 8 excluded.
* `conveyance`: not available; dropped from scope (no conveyance dimension in any view).
* `premium_basis`: written gross premium (USD) is the loss ratio denominator; no earned or net premium.
* `fx_rate_type` ECLIPSE, `fx_rate_date` latest rate on or before valued_as_of (current) or MovementDate (movements); `loss_ratio_currency` USD only.
* `premium_client_attribution`: client of the policy's claims; 10 policies without claims are unassigned (drives x-028).
* `client_grain`: party_id; `underwriting_year`: year(pas_policy.inception) (2026 has premium but no claims).
* `general_average_definition`: staging interest = 'general average' with the participation rebuild.
* `recoveries_zero`: accepted; net equals gross today (affects x-040 and net loss ratio answers).
* `staging_filter`, `failed_join_global_client_id`, `data_quality_budget`, `control_tolerance_reading`: accepted as recommended.
* Gate 2 `reconciliation_result_client_incurred_claims` and `control_coverage`: accepted; USD amounts, premium, general average and loss ratios are not checked against any control.

## Other changes

Use the `other_changes` question for anything else to change before acceptance, for example publishing the UC Pages (they are DRAFT), linking pages to the metric views, or renaming the agent for production.
