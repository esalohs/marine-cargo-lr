# Tuning Plan 01 — APPLIED (iteration 1)

Baseline evaluation: iteration 0, eval run `01f1fce5bdd112feb31be4e93411d936`.
Iteration 1 evaluation: eval run `01f1fcece9d91c3e9376f86b44d7a464`. Tuning 88/114 (77.2%), holdout 32/39 (82.1%).

Tuning accuracy: 76.3% (87/114). Holdout accuracy (numbers only): 59.0% (23/39).

27 tuning-split questions failed. Each is classified below with one triage category and a ladder step.

## Category summary

| Category | Count |
|---|---|
| Ambiguity | 11 |
| Join issue | 7 |
| Missing measure | 4 |
| Synonym gap | 3 |
| Filter/edge | 2 |

## Ladder step summary

| Step | Description | Count |
|---|---|---|
| 1 | Metric-view comment | 4 |
| 2 | Synonyms | 3 |
| 5 | Expression / FILTER | 2 |
| 7 | Join fix | 7 |
| 9 | Agent instruction | 11 |

## Failed tuning questions

| Key | Category | Step | Question | Reason |
|---|---|---|---|---|
| a-018 | Join issue | 7 | What percentage of claims involve general average each year, with GA claims taken from the interest detail and all claims from the claim detail? | Expected join of claim_interest GA counts with claims total counts; Genie queried interest table only |
| a-024 | Missing measure | 1 | What percentage of incurred comes from general average in each underwriting year? | Expected General Average Share of Incurred measure; Genie computed percentage manually |
| a-025 | Join issue | 7 | For covers expiring during 2025, what have their claims paid and what share of their incurred is paid? | Expected join of policy (expiry filter) with claims paid; Genie structured join differently |
| a-034 | Join issue | 7 | For each underwriting year, show written premium next to the paid losses and the share of incurred that has been paid. | Expected join of policy premium with claims paid+ratio; Genie joined differently |
| a-038 | Ambiguity | 9 | Which five clients have the biggest incurred losses in USD? | Expected claims table with Client Party ID; Genie used client_year_currency without Client Party ID |
| b-001 | Join issue | 7 | Split policies into those with and without claims and show premium and the amount paid on their claims. | Expected join of policy (Has Claims) with claims paid; Genie used single-table query |
| b-003 | Synonym gap | 2 | Show indemnity paid as a share of written premium per underwriting year. | 'indemnity paid' not mapped to Paid Indemnity measure on claim_interest |
| b-004 | Synonym gap | 2 | What is our paid loss ratio by underwriting year, paid claims over written premium? | 'paid loss ratio' unrecognized; Genie failed to generate SQL |
| b-016 | Join issue | 7 | Show the loss ratio net of recoveries by underwriting year, with the salvage and subrogation recovered on the claims. | Expected join of policy net LR with claims recoveries; Genie structured join differently |
| b-030 | Ambiguity | 9 | Show recoveries in dollars from the client totals by year next to the loss ratio net of recoveries. | Expected year-level aggregation; Genie added Client Name breakdown |
| b-033 | Missing measure | 1 | How many claim records per currency are there in each underwriting year? | Expected Claim Count (per Currency) from client_year_currency; Genie used Claim Count from claims |
| b-040 | Ambiguity | 9 | For each underwriting year, what are outstanding reserves as a percentage of the premium written? | Expected outstanding reserves / premium; Genie computed different ratio |
| b-045 | Ambiguity | 9 | What share of USD gross incurred has already been paid, by underwriting year? | Expected paid/incurred ratio from client_year_currency; Genie used claims and multiplied by 100 |
| b-046 | Missing measure | 1 | List the GA claims with their underwriting year, total incurred in dollars and the part of it that is general average. | Expected General Average Share of Incurred from claim_interest; Genie computed manually |
| x-003 | Filter/edge | 5 | How much premium sits on policies with no client assigned, and how does total premium compare with total incurred in the reconciled client figures? | Expected FILTER(WHERE Client Party ID IS NULL) on premium; Genie used separate WHERE |
| x-004 | Ambiguity | 9 | Which clients have claims in more than one currency? Compare their distinct claim count with the per-currency count. | Expected claim_count vs claim_currency_count comparison; Genie counted currencies differently |
| x-005 | Ambiguity | 9 | Which insureds still have open claims, and how much premium have they written with us? | Expected join with policy premium; Genie structured query differently |
| x-007 | Ambiguity | 9 | Which ten claims have the largest expenses incurred in USD? | Expected claim_interest WHERE Interest='expenses'; Genie used different filter approach |
| x-022 | Synonym gap | 2 | How much of each year's written premium has gone on paid fees for adjusters and surveyors? | 'paid fees for adjusters' not mapped to Paid Fees measure on claim_interest |
| x-031 | Join issue | 7 | By client, show fees paid in dollars next to their total paid claims from the reconciled client figures. | Expected join on Client Party ID; Genie joined on Client Name |
| x-039 | Ambiguity | 9 | What share of each year's total incurred is claims-handling expenses? | Expected expense share via interest-level query; Genie structured differently |
| x-041 | Ambiguity | 9 | Which ten clients have the most general average incurred in USD? | Expected Client Party ID in output; Genie used RANK() window fn |
| x-042 | Join issue | 7 | For each client, show native-currency incurred per currency from the claim detail together with the client's total premium in dollars. | Expected Client Party ID in join; Genie joined on Client Name |
| x-046 | Ambiguity | 9 | How many claims and how much gross incurred came from general average policies versus the rest? | Expected policy-level Has General Average grouping; Genie used claims |
| x-054 | Filter/edge | 5 | List the claims under open cover 95025M25 with their incurred in USD. | Expected Policy Number in output for open cover filter; Genie omitted it |
| x-055 | Ambiguity | 9 | By year, what is the average indemnity paid per claim, and what is that year's loss ratio? | Expected claim_interest Paid Indemnity with claims join; Genie used different approach |
| x-059 | Missing measure | 1 | Which underwriting years still have part of their incurred unpaid? | Expected Paid to Incurred Ratio measure; Genie computed ratio manually |

## Proposed fixes

### Step 1 — Metric-view comment (4 questions) — applied

Add or improve comments on the following measures so Genie discovers them:

* `Claim Count (per Currency)` on client_year_currency — applied: added comment + synonyms. Outcome: b-033 true id b-020 still failing (Genie adds Original Currency breakdown). Deferred to plan 02 step 1.
* `General Average Share of Incurred` on claim_interest — applied: added comment + 5 synonyms. Outcome: a-024 true id a-026 (holdout); b-046 true id x-017 (holdout). Cannot verify.
* `Paid to Incurred Ratio` on claims — applied: added comment + 3 synonyms. Outcome: x-059 true id a-022 now passes.

### Step 2 — Synonyms (3 questions) — applied

Add synonyms so Genie maps natural-language terms to the correct measures:

* 'indemnity paid', 'paid indemnity' → `Paid Indemnity (USD)` on claim_interest — applied. Outcome: b-003 true id x-030 still failing (cross-view join issue, not synonym). Deferred to plan 02 step 9.
* 'paid loss ratio' — not added as synonym (no single measure computes it; it needs cross-view). Outcome: b-004 true id x-002 still failing. Deferred to plan 02 step 8 (glossary).
* 'paid fees for adjusters and surveyors' → `Paid Fees (USD)` on claim_interest — applied: 5 synonyms added. Outcome: x-022 true id x-004 still failing (cross-view join issue). Deferred to plan 02 step 9.

### Step 5 — Expression / FILTER (2 questions) — applied via step 7 comments

Teach Genie the MEASURE(...) FILTER (WHERE ...) pattern:

* Unassigned-client premium — applied: added FILTER(NULL) guidance to policy Client Party ID comment. Outcome: x-003 true id x-028 still failing (got unassigned premium but missed cross-view comparison). Deferred to plan 02 step 9.
* Open-cover claim listing — applied: added Policy Number join-key comment on claims. Outcome: x-054 true id a-019 (holdout). Cannot verify.

### Step 7 — Join fix (7 questions) — applied

Guide Genie to use the correct join keys and cross-table patterns:

* Client Party ID as the client key (not Client Name) — applied: added key comment to all 4 views. Outcome: a-038 true id a-005 (holdout, now passes); x-031 true id x-059 now passes; x-041 true id a-034 now passes; x-042 true id x-054 now passes.
* Two-CTE join pattern — applied: added "aggregate separately and join" guidance to all 4 view comments. Outcome: a-018 true id x-050 still failing; a-025 true id x-032 still failing; a-034 true id x-001 now passes; b-001 true id x-053 (holdout); b-016 true id x-014 still failing. Deferred to plan 02 step 9.

### Step 9 — Agent instruction (11 questions) — NOT applied (MV-first)

Agent instructions deferred to plan 02. MV steps 1/2/5/7 were tried first in iteration 1.

* b-030 (recoveries by year) true id x-040 — still failing. Deferred to plan 02 step 1 + 9.
* b-040 (outstanding/premium) true id x-029 — still failing. Deferred to plan 02 step 8 + 9.
* b-045 (share of incurred paid) true id b-018 — now passes.
* x-004 (claims in multiple currencies) true id x-045 — holdout. Cannot verify.
* x-005 (insureds with open claims) true id x-025 — now passes.
* x-007 (largest expenses) true id a-037 — still failing. Deferred to plan 02 step 1.
* x-039 (expense share) true id x-055 — still failing. Deferred to plan 02 step 6.
* x-041 (top GA clients) true id a-034 — now passes (Client Party ID key comment fixed it).
* x-046 (GA policies grouping) true id b-053 — now passes.
* x-054 (claims under open cover) true id a-019 — holdout. Cannot verify.
* x-055 (avg indemnity + LR) true id x-056 — still failing. Deferred to plan 02 step 9.

## Priority

Steps 1-2 (measure comments and synonyms) are lowest-effort and cover 7 questions. Step 7 (join fixes) covers 7 questions and may require agent instructions. Step 9 (agent instructions) covers 11 questions and is the highest-effort bucket.
