# Tuning Summary — marine_cargo_loss_ratio Genie Agent

Written by session 17 (wave 13, build run 819822750933730) on 2026-12-21, from `accuracy_history.json`, `tuning_plan_01.md`-`tuning_plan_04.md` and `iterations/00_baseline.md`-`iterations/06.md`. Holdout figures are numbers only; no holdout question was read or triaged.

## Result

Stop rule: reached at iteration 4 (`benchmark.asymptote`, SDK 0.1.9: tuning accuracy gained < 3.63 pp (max(1.0 pp, 1 SE = 3.63 pp)) in each of the last 2 iterations; holdout within 2.0 pp of its best). `fix_iterations` 4 (MIN_FIX_ITERATIONS 3 met), `last_deltas_pp` [2.6316, 1.7543], `holdout_gap_pp` 0.0, `exhausted` false. Iterations 5 and 6 recorded `converged at iteration 4` and changed nothing.

Final accuracy (iteration 4, eval run `01f1fd01ec661930ab915bb4ca053a0a`): tuning 81.6% (93/114), holdout 94.9% (37/39), overall 85.0% (130/153). Accuracy targets are recorded here, not gated.

## Accuracy curve

| Iteration | Label | Eval run | Tuning accuracy | Delta (pp) | Holdout accuracy | Holdout gap to best (pp) |
|---|---|---|---|---|---|---|
| 0 | baseline | 01f1fce5bdd112feb31be4e93411d936 | 76.3% (87/114) | — | 59.0% (23/39) | 0.0 |
| 1 | iteration_01 | 01f1fcece9d91c3e9376f86b44d7a464 | 77.2% (88/114) | +0.88 | 82.1% (32/39) | 0.0 |
| 2 | iteration_02 | 01f1fcf4936313c1bd787592cc907ae6 | 77.2% (88/114) | 0.00 | 84.6% (33/39) | 0.0 |
| 3 | iteration_03 | 01f1fcfb6bcc1f83a4158fb8f1e31ae3 | 79.8% (91/114) | +2.63 | 82.1% (32/39) | 2.56 |
| 4 | iteration_04 | 01f1fd01ec661930ab915bb4ca053a0a | 81.6% (93/114) | +1.75 | 94.9% (37/39) | 0.0 |
| 5 | converged | none (no evaluation) | — | — | — | — |
| 6 | converged | none (no evaluation) | — | — | — | — |

Caveat: the baseline per-split numbers are unreliable. Session 11 mapped question ids to splits with a sorted zip instead of `benchmark.benchmark_id`, so 60 of 153 questions carried the wrong split label and plan 01 triaged 6 questions whose true split is holdout (a-026, x-053, x-017, a-005, x-045, a-019); see `tuning_plan_02.md`. From iteration 1 onward the correct `benchmark.assign_splits` mapping is used. Overall accuracy is comparable throughout (110 -> 120 -> 121 -> 123 -> 130 of 153).

## Changes by ladder step

| Step | Layer | Iterations | Actions applied | Actions reverted |
|---|---|---|---|---|
| 1 | metric view comment | 1, 2, 3 | It1: comment + synonyms on Paid to Incurred Ratio (claims), General Average Share of Incurred (claim_interest), Claim Count (per Currency) (client_year_currency). It2: Gross Incurred Loss (USD) expenses/cargo filter guidance, Paid Indemnity / Paid Fees original-currency notes (claim_interest), Claim Count (per Currency) and Recoveries (USD) year-level notes (client_year_currency), Claim Severity (USD) policy-grain note (policy). It3: Gross Incurred Loss (USD) comment narrowed to the base definition | It3 reverted the it2 Gross Incurred Loss (USD) expenses/cargo guidance (it regressed a-018, a-024, a-034; a-018 and a-024 recovered) |
| 2 | metric view synonyms | 1 | Paid Indemnity (USD): indemnity paid, paid indemnity. Paid Fees (USD): adjuster fees, surveyor fees, fees for adjusters | none |
| 3 | metric view display_name | — | none | none |
| 4 | metric view format | — | none (no unit_mismatch failures) | none |
| 5 | measure expression / FILTER | 1 | Applied as comments under step 7: FILTER(WHERE Client Party ID IS NULL) guidance on policy, Policy Number join-key comment on claims | none |
| 6 | new measure / dimension | — | Proposed in plan 02 (Expenses Incurred (USD), Cargo Incurred (USD) on claim_interest) but not applied: no step 6 entry in accuracy_history.json | none |
| 7 | join fix | 1 | Client Party ID key comment on all 4 views; aggregate-separately-and-join guidance in claims, claim_interest and policy view comments; Interest exact filter values comment (claim_interest) | none |
| 8 | glossary + UC Pages | 2 | Paid Loss Ratio (updated body), Outstanding Reserves to Premium Ratio (new), Indemnity Share of Premium (new); UC Pages upserted (DRAFT) | none |
| 9 | agent instruction | 2, 3 | It2: cross-view CTE join pattern on the shared key; ORDER BY + LIMIT for top-N (not RANK/ROW_NUMBER); run the query even if the result is null/zero. It3: cross-view rule softened from 'never query two views in one SELECT' to 'prefer CTEs, avoid ungrouped' | It3 replaced the strict it2 wording (it regressed x-031, x-047, x-054; x-031 and x-054 recovered) |
| 10 | agent example SQL | 4 | Example SQL 1: interest breakdown as share of premium (claim_interest + policy on Underwriting Year). Example SQL 2: paid/outstanding vs premium by year (claims + policy on Underwriting Year). Example SQL 3: policy-number join with date filter (policy filtered + claims on Policy Number) | none |

## Agent-layer changes

Final agent layer: 3 text instructions (one softened in iteration 3) and 3 example SQL. Every one has an exhaustion record in the tuning plans (`tuning_plan_02.md` step 9, `tuning_plan_03.md` exhaustion records, `tuning_plan_04.md` exhaustion records).

| Change | Question ids | Why the metric view / glossary steps were not enough (exhaustion record) |
|---|---|---|
| Instruction: cross-view CTE join on the shared key (it2), softened in it3 | x-003, x-004, x-005, x-012, x-014, x-015, x-029, x-030, x-032, x-033, x-041, x-042, x-048, x-050, x-055, x-056, x-062 | Step 7 view-comment join guidance (it1) and step 1 comments (it1-it2) left Genie combining two views in one SELECT; no single measure can express a two-view ratio; step 8 covered only the named ratios (plan 02) |
| Instruction: ORDER BY + LIMIT for top-N | b-046 (fixed in it2), a-034 | Ranking style is query structure, not metric view metadata; no MV step applies (plan 02) |
| Instruction: run the query even when the result is null/zero | b-050 (fixed in it2) | Genie answered in text; null handling of the measure was already correct, so steps 1-8 do not apply (plan 02) |
| Example SQL 1: interest breakdown as share of premium | x-012, x-055, x-056 | Steps 1, 7 (it1), 8 not applicable (it2), 9 (it2), 1 (it3) all still failing (plan 04) |
| Example SQL 2: paid/outstanding vs premium by year | x-029, x-030, x-014 | Steps 1, 7 (it1), 8 (it2, not applicable for x-014), 9 (it2), 1 (it3) still failing; x-014 fixed by this example (plan 04) |
| Example SQL 3: policy-number join with date filter | x-032, x-048 | Steps 1, 7 (it1), 9 (it2), 1 (it3) still failing (plan 04) |

## Remaining tuning-split failures

21 tuning-split questions fail at iteration 4 (ids mapped from `iterations/04.md` question text to `docs/tuning/benchmark/` with `benchmark.load_question_set`; all 21 are in the tuning split). 17 are cross-view.

| Question id | Views | Category | Steps tried | Recommended next fix |
|---|---|---|---|---|
| x-002 | policy + claims | Join issue (paid loss ratio) | 2 (it1, not applicable), 8 (it2), 9 (it2-3) | Step 6 is blocked (two-view ratio); a published cross-view table or a policy-grain Paid Loss measure (step 7: move measure to the right grain) |
| x-003 | policy + claim_interest | Join issue | 5/7 (it1), 9 (it2-3) | Step 7: expose GA incurred at policy grain so the comparison is one join |
| x-004 | policy + claim_interest | Join issue | 2 (it1), 9 (it2-3) | Step 10 pattern exists (Example 1); consider step 7 measure at policy grain |
| x-012 | policy + claim_interest | Join issue | 1, 7 (it1), 8 n/a, 9 (it2), 1 (it3), 10 (it4) | Step 6 Cargo / Expenses Incurred measures (proposed in plan 02, never applied) |
| x-015 | policy + claims | Join issue (Policy Number) | 7 (it1), 9 (it2-3) | Step 7: claim participation line count at policy grain |
| x-019 | claims + policy | Join issue / Ambiguity (two severity measures) | 1 (it2, Claim Severity note), 9 (it2-3) | Step 1: state in both Claim Severity comments how they differ; possible benchmark review |
| x-020 | policy + claims | Join issue | 7 (it1), 9 (it2-3) | Step 7: claims per policy and average incurred per claim at one grain |
| x-028 | policy + client_year_currency | Filter / edge + Join issue | 5 via 7 (it1), 9 (it2-3) | Step 10 example for the unassigned-client comparison if the owner accepts more agent SQL |
| x-029 | policy + claims | Join issue | 1, 7 (it1), 8 (it2), 9 (it2), 1 (it3), 10 (it4) | Step 7: Outstanding Loss Reserve at policy grain |
| x-030 | policy + claim_interest | Join issue | 2, 7 (it1), 8 (it2), 9 (it2), 1 (it3), 10 (it4) | Step 7: Paid Indemnity at policy grain |
| x-032 | policy + claims | Join issue (Policy Number, date filter) | 1, 7 (it1), 9 (it2), 1 (it3), 10 (it4) | Step 7: claims paid at policy grain with expiry date |
| x-040 | client_year_currency + policy | Ambiguity (adds client breakdown) | 1 (it1-2), 9 (it2-3) | Step 1: tighten Recoveries (USD) comment; review grading of extra columns |
| x-042 | claims + policy | Join issue (regressed in it3) | 7 (it1, passed it2), 9 softening (it3) | Investigate the it3 instruction softening effect; step 10 client-level example |
| x-048 | policy + claims | Join issue (Policy Number, date filter) | 1, 7 (it1), 9 (it2), 1 (it3), 10 (it4) | As x-032 |
| x-050 | claim_interest + claims | Join issue | 7 (it1), 9 (it2-3) | Step 7: GA claim count on the claims view (Has General Average) |
| x-055 | claim_interest + policy | Ambiguity (expenses vs Paid Fees) | 1 (it1-3), 6 proposed not applied, 9 (it2), 10 (it4) | Step 6 Expenses Incurred (USD) measure |
| x-056 | claim_interest + policy | Join issue | 1, 7 (it1), 9 (it2), 1 (it3), 10 (it4) | Step 7: average indemnity per claim at one grain |
| a-034 | claim_interest | Ambiguity (top-10 GA incurred columns; regressed in it2) | 1 (it2 regressed, it3 revert), 9 top-N (it2) | Step 6 General Average Incurred (USD) measure; benchmark coverage would need the measure tagged (owner) |
| a-037 | claim_interest | Filter / edge (expenses filter, output shape) | 1 (it1-3) | Step 6 Expenses Incurred (USD) measure |
| b-020 | client_year_currency | Ambiguity (adds Original Currency breakdown; passed it2) | 1 (it1, it2) | Step 3 display_name or step 1 wording on Claim Count (per Currency) |
| b-036 | policy | Filter / edge (client name filter; SQL did not succeed) | none before it4 (new failure in it4) | Step 1/2: Client Name comment and synonyms with exact-match guidance; check the client name value in the data |

Most remaining failures are the same structural problem: two metric views at different grains combined in one answer. The metric view ladder steps for these are exhausted except steps 6/7 (new right-grain measures or a published cross-view table), which were proposed but not applied in this build. They are the recommended next lever, ahead of more agent example SQL.

## Benchmark defects reported

None recorded in iterations 1-4. The benchmark was not edited after the baseline.
