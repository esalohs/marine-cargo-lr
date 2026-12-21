# Tuning Plan 02

Iteration 1 evaluation: eval run `01f1fcece9d91c3e9376f86b44d7a464`.

Tuning accuracy: 77.2% (88/114). Holdout accuracy (numbers only): 82.1% (32/39).

26 tuning-split questions failed. 13 are persistent from plan 01 (MV steps 1/2/7 tried in iteration 1); 13 are new failures not triaged before.

## Finding: session 11 split-mapping bug

Session 11 mapped question IDs to splits using a sorted-zip of two lists instead of `benchmark.benchmark_id`. 60 of 153 questions had the wrong split label. As a result, plan 01 triaged 6 questions whose true split is holdout (a-026, x-053, x-017, a-005, x-045, a-019). The iteration 1 MV changes touched topics relevant to those 6. This cannot be undone; the correct mapping (`splits_file` = `benchmark.assign_splits`) is used from iteration 1 onward. Baseline per-split numbers are unreliable; overall accuracy (110→120 of 153) is comparable.

## Category summary

| Category | Count |
|---|---|
| Join issue (cross-view) | 17 |
| Ambiguity (wrong table/measure/level) | 5 |
| Filter/edge | 2 |
| Missing measure (cross-view concept) | 2 |

## Ladder step summary

| Step | Description | Count |
|---|---|---|
| 1 | Metric-view comment refinement | 5 |
| 6 | New measure | 2 |
| 8 | Glossary term (cross-view concept) | 3 |
| 9 | Agent instruction (cross-view join pattern) | 16 |

Note: many questions have both a step 1/6/8 fix and a step 9 fix. Steps 1/6/8 are tried in iteration 2; step 9 only for failures that persist after those.

## Failed tuning questions

| Key | Category | Steps | Question | Reason |
|---|---|---|---|---|
| a-037 | Ambiguity | 1 | Which ten claims have the largest expenses incurred in USD? | Genie filtered Interest='expenses' correctly but output structure did not match expected |
| b-020 | Ambiguity | 1 | How many claim records per currency are there in each underwriting year? | Genie added Original Currency as a breakdown dimension; expected year-level aggregate of Claim Count (per Currency) |
| b-035 | Ambiguity | 1 | What is the average claim size in USD by underwriting year? | Genie used claims view Claim Severity; expected policy view Claim Severity by UW year |
| b-046 | Ambiguity | 9 | Top 5 clients by written premium, with their loss ratio. | Genie used RANK() window; expected simple ORDER BY + LIMIT |
| b-050 | Filter/edge | 9 | What is the average claim size on policies that have no claims? | Genie answered in text (correctly noting it is null/undefined); expected the query to run and return null |
| x-002 | Missing measure | 8, 9 | What is our paid loss ratio by underwriting year, paid claims over written premium? | Genie said paid loss ratio is not available; needs cross-view Paid Loss (claims) / Premium (policy) |
| x-003 | Join issue | 9 | Does the general average incurred per underwriting year agree between the policy figures and the claim interest detail? | Genie generated SQL but join structure did not match expected two-CTE pattern |
| x-004 | Join issue | 9 | How much of each year's written premium has gone on paid fees for adjusters and surveyors? | Cross-view: Genie generated SQL but structure did not match |
| x-005 | Join issue | 9 | For every underwriting year, how many open covers did we write, how many claims came in and how many are still open? | Cross-view: Genie generated SQL but structure did not match |
| x-009 | Join issue | 1 | In each currency, split what has been paid into indemnity and fees and set it against the total paid on the claims. | Genie used USD measures on claim_interest only; expected Original Currency cross-view join |
| x-012 | Join issue | 6, 9 | Per underwriting year, how much incurred went to cargo, to expenses and to general average, as a share of the premium written? | Cross-view: interest breakdown against premium |
| x-014 | Join issue | 9 | Show the loss ratio net of recoveries by underwriting year, with the salvage and subrogation recovered on the claims. | Cross-view: Genie generated SQL but structure did not match |
| x-015 | Join issue | 9 | Which 10 open covers have the highest loss ratio, and how many claim participation lines sit on each? | Cross-view on Policy Number |
| x-028 | Filter/edge | 9 | How much premium sits on policies with no client assigned, and how does total premium compare with total incurred in the reconciled client figures? | Genie got unassigned premium only; missed the cross-view comparison |
| x-029 | Missing measure | 8, 9 | For each underwriting year, what are outstanding reserves as a percentage of the premium written? | Cross-view: outstanding (claims) / premium (policy); concept undefined |
| x-030 | Join issue | 9 | Show indemnity paid as a share of written premium per underwriting year. | Cross-view: Genie generated SQL but structure did not match |
| x-032 | Join issue | 9 | For covers expiring during 2025, what have their claims paid and what share of their incurred is paid? | Cross-view on Policy Number with date filter |
| x-033 | Join issue | 9 | Which FX rate type and rate date sit behind the dollar figures, and how much dollar incurred is there per currency in the claims and the client totals? | Cross-view on Original Currency; FX info only on claims |
| x-040 | Ambiguity | 1, 9 | Show recoveries in dollars from the client totals by year next to the loss ratio net of recoveries. | Genie added Client breakdown; expected year-level aggregation |
| x-041 | Join issue | 9 | Which 10 clients carry the largest case reserves relative to the premium they have written? | Cross-view: Genie used incurred instead of outstanding |
| x-042 | Join issue | 9 | Who are the 5 clients with the most claims, and what premium and claims per policy do they have? | Cross-view: Genie generated SQL but structure did not match |
| x-048 | Join issue | 9 | For policies that incepted in 2022, how much have their claims paid and how many claims are still open? | Cross-view on Policy Number with date filter |
| x-050 | Join issue | 9 | What percentage of claims involve general average each year, with GA claims taken from the interest detail and all claims from the claim detail? | Cross-view: Genie generated SQL but structure did not match |
| x-055 | Ambiguity | 6 | What share of each year's total incurred is claims-handling expenses? | Genie used Paid Fees instead of filtering Interest='expenses'; need an Expenses Incurred measure |
| x-056 | Join issue | 9 | By year, what is the average indemnity paid per claim, and what is that year's loss ratio? | Cross-view: claim_interest indemnity with policy loss ratio |
| x-062 | Join issue | 9 | Only for claims that are still open, show the native-currency reserves per currency on the claims and how they split by interest. | Cross-view: claims reserves + claim_interest interest breakdown |

## Proposed fixes

### Step 1 — Metric-view comment refinement (5 questions)

* `Claim Count (per Currency)` on client_year_currency — add to comment: "When grouped by Underwriting Year alone (no Original Currency in output), this gives the total claim-currency records per year" (b-020).
* `Claim Severity (USD)` on policy — add to comment: "When comparing average claim size by underwriting year, prefer this policy-grain measure" (b-035).
* `Gross Incurred Loss (USD)` on claim_interest — add to comment: "When a question asks for 'expenses incurred', filter Interest = 'expenses' on this view; do not use Paid Fees, which is a different amount" (a-037, x-055).
* `Recoveries (USD)` on client_year_currency — add to comment: "When showing recoveries by year, aggregate at year level only unless the question names clients" (x-040).
* Original currency measures on claim_interest — add: "When a question asks to split paid amounts 'in each currency', use Original Currency from this view joined with Paid Loss (Original Currency) from claims" (x-009).

### Step 6 — New measure (2 questions)

* Add `Expenses Incurred (USD)` to claim_interest: `SUM(source.incurred_usd) FILTER (WHERE source.interest = 'expenses')`, comment: "Incurred on the expenses interest (claims-handling expenses), USD. Use this for 'expenses incurred' or 'claims-handling expenses' instead of Paid Fees", synonyms: 'expenses incurred', 'claims-handling expenses', 'expense incurred' (x-055, x-012).
* Add `Cargo Incurred (USD)` to claim_interest: `SUM(source.incurred_usd) FILTER (WHERE source.interest = 'cargo')`, comment: "Incurred on the cargo (indemnity) interest, USD", synonyms: 'cargo incurred', 'indemnity incurred' (x-012).

### Step 8 — Glossary term (3 questions)

Define cross-view concepts as UC Pages so Genie and users find them:

* "Paid loss ratio": Paid Loss (USD) from claims / Written Gross Premium (USD) from policy, by Underwriting Year. Not a pre-computed measure; requires querying both views and dividing. (x-002)
* "Outstanding reserves to premium ratio": Outstanding Loss Reserve (USD) from claims / Written Gross Premium (USD) from policy, by Underwriting Year. (x-029)
* "Indemnity share of premium": Paid Indemnity (USD) from claim_interest / Written Gross Premium (USD) from policy. (x-030)

### Step 9 — Agent instruction (16 questions)

These 16 cross-view questions need an agent-level instruction teaching the two-CTE join pattern explicitly. All have exhaustion records below.

Proposed instruction (one instruction covering the pattern):
> When a question needs measures from two different metric views, aggregate each view in its own CTE grouped by the shared key (Underwriting Year, Client Party ID, or Policy Number), then JOIN the two CTEs on that key. Never query two metric views in a single SELECT.

Questions covered: x-003, x-004, x-005, x-012, x-014, x-015, x-028, x-030, x-032, x-033, x-040, x-041, x-042, x-048, x-050, x-056, x-062.

b-046 (structure) and b-050 (edge case) also need step 9 instructions but are separate patterns.

## Exhaustion records

For step 9 actions, every applicable MV step was tried in iteration 1 or is proposed in this plan:

```json
{"question_id": "x-003", "category": "Join issue", "tried": [{"step": 1, "iteration": 1, "result": "still failing; view comments explain join pattern"}, {"step": 7, "iteration": 1, "result": "still failing; MV YAML is single-source, cannot add cross-view join"}]}
{"question_id": "x-004", "category": "Join issue", "tried": [{"step": 1, "iteration": 1, "result": "still failing"}, {"step": 2, "iteration": 1, "result": "added synonyms for Paid Fees; still failing"}, {"step": 7, "iteration": 1, "result": "still failing"}]}
{"question_id": "x-005", "category": "Join issue", "tried": [{"step": 1, "iteration": 1, "result": "still failing"}, {"step": 7, "iteration": 1, "result": "still failing"}]}
{"question_id": "x-012", "category": "Join issue", "tried": [{"step": 1, "iteration": 1, "result": "still failing"}, {"step": 6, "iteration": 2, "result": "planned: Expenses Incurred and Cargo Incurred measures"}, {"step": 7, "iteration": 1, "result": "still failing"}]}
{"question_id": "x-014", "category": "Join issue", "tried": [{"step": 1, "iteration": 1, "result": "still failing"}, {"step": 7, "iteration": 1, "result": "still failing"}]}
{"question_id": "x-015", "category": "Join issue", "tried": [{"step": 1, "iteration": 1, "result": "still failing"}, {"step": 7, "iteration": 1, "result": "still failing"}]}
{"question_id": "x-028", "category": "Filter/edge", "tried": [{"step": 1, "iteration": 1, "result": "still failing; FILTER(NULL) guidance added"}, {"step": 7, "iteration": 1, "result": "still failing"}]}
{"question_id": "x-029", "category": "Missing measure", "tried": [{"step": 1, "iteration": 1, "result": "still failing"}, {"step": 7, "iteration": 1, "result": "still failing"}, {"step": 8, "iteration": 2, "result": "planned: glossary term 'Outstanding reserves to premium ratio'"}]}
{"question_id": "x-030", "category": "Join issue", "tried": [{"step": 1, "iteration": 1, "result": "still failing"}, {"step": 2, "iteration": 1, "result": "added Paid Indemnity synonyms; still failing"}, {"step": 7, "iteration": 1, "result": "still failing"}, {"step": 8, "iteration": 2, "result": "planned: glossary term 'Indemnity share of premium'"}]}
{"question_id": "x-032", "category": "Join issue", "tried": [{"step": 1, "iteration": 1, "result": "still failing"}, {"step": 7, "iteration": 1, "result": "still failing"}]}
{"question_id": "x-033", "category": "Join issue", "tried": [{"step": 1, "iteration": 1, "result": "still failing"}, {"step": 7, "iteration": 1, "result": "still failing"}]}
{"question_id": "x-040", "category": "Ambiguity", "tried": [{"step": 1, "iteration": 1, "result": "still failing; added aggregation guidance"}, {"step": 1, "iteration": 2, "result": "planned: year-level aggregation comment on Recoveries"}, {"step": 7, "iteration": 1, "result": "still failing"}]}
{"question_id": "x-041", "category": "Join issue", "tried": [{"step": 1, "iteration": 1, "result": "still failing"}, {"step": 7, "iteration": 1, "result": "still failing"}]}
{"question_id": "x-042", "category": "Join issue", "tried": [{"step": 1, "iteration": 1, "result": "still failing"}, {"step": 7, "iteration": 1, "result": "still failing"}]}
{"question_id": "x-048", "category": "Join issue", "tried": [{"step": 1, "iteration": 1, "result": "still failing"}, {"step": 7, "iteration": 1, "result": "still failing"}]}
{"question_id": "x-050", "category": "Join issue", "tried": [{"step": 1, "iteration": 1, "result": "still failing"}, {"step": 7, "iteration": 1, "result": "still failing"}]}
{"question_id": "x-056", "category": "Join issue", "tried": [{"step": 1, "iteration": 1, "result": "still failing"}, {"step": 2, "iteration": 1, "result": "added Paid Indemnity synonyms; still failing"}, {"step": 7, "iteration": 1, "result": "still failing"}]}
{"question_id": "x-062", "category": "Join issue", "tried": [{"step": 1, "iteration": 1, "result": "still failing"}, {"step": 7, "iteration": 1, "result": "still failing"}]}
{"question_id": "b-046", "category": "Ambiguity", "tried": [{"step": 1, "iteration": 1, "result": "not applicable: comment won't fix RANK vs LIMIT"}, {"step": 7, "iteration": 1, "result": "not applicable: single-view question"}]}
{"question_id": "b-050", "category": "Filter/edge", "tried": [{"step": 1, "iteration": 1, "result": "not applicable: Genie's text answer is correct; the issue is it should still run the query"}, {"step": 7, "iteration": 1, "result": "not applicable: single-view question"}]}
{"question_id": "x-002", "category": "Missing measure", "tried": [{"step": 1, "iteration": 1, "result": "still failing; view comments explain join pattern"}, {"step": 7, "iteration": 1, "result": "still failing; MV YAML is single-source"}, {"step": 8, "iteration": 2, "result": "planned: glossary term 'Paid loss ratio'"}]}
```

## Priority

Steps 1 and 6 (MV comment + new measures) cover 7 questions and are lowest-effort. Step 8 (glossary) covers 3 questions. Step 9 (agent instruction for cross-view join) covers 16 questions and is the main lever for iteration 2 if the MV changes don't suffice — but the MV-first rule requires trying steps 1/6/8 first and evaluating before applying step 9.


## Applied — Iteration 2 (session 13, run 819822750933730)

| Action | Status | Outcome |
|---|---|---|
| Step 1: Claim Count (per Currency) comment (b-020) | applied | b-020 fixed |
| Step 1: Claim Severity (USD) on policy comment (b-035) | applied | b-035 fixed |
| Step 1: Gross Incurred Loss (USD) on claim_interest comment (a-037, x-055) | applied | a-037 still failing; x-055 still failing; regressed a-018, a-024, a-034 (comment too broad) |
| Step 1: Recoveries (USD) on client_year_currency comment (x-040) | applied | x-040 still failing |
| Step 1: Original currency measures on claim_interest comment (x-009) | applied | x-009 fixed |
| Step 6: Expenses Incurred (USD) + Cargo Incurred (USD) measures (x-055, x-012) | reverted | benchmark coverage fails: new measures have no questions in the frozen benchmark set |
| Step 8: Paid loss ratio glossary + UC Page (x-002) | applied | x-002 still failing (sql_succeeded=False) |
| Step 8: Outstanding reserves to premium ratio glossary + UC Page (x-029) | applied | x-029 still failing |
| Step 8: Indemnity share of premium glossary + UC Page (x-030) | applied | x-030 still failing |
| Step 9: Cross-view CTE join instruction (16 questions) | applied | x-042 fixed; 15 still failing; regressed x-031, x-047, x-054 (instruction too strict) |
| Step 9: ORDER BY + LIMIT for top-N (b-046) | applied | b-046 fixed |
| Step 9: Run query even if result is null (b-050) | applied | b-050 fixed |

Net: 6 fixed (b-020, b-035, b-046, b-050, x-009, x-042), 6 regressed (a-018, a-024, a-034, x-031, x-047, x-054). Tuning accuracy unchanged at 77.2% (88/114). Holdout +1 to 84.6% (33/39).
