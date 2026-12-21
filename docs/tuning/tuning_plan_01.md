# Tuning Plan 01

Baseline evaluation: iteration 0, eval run `01f1fce5bdd112feb31be4e93411d936`.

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

### Step 1 — Metric-view comment (4 questions)

Add or improve comments on the following measures so Genie discovers them:

* `Claim Count (per Currency)` on mv_marine_cargo_loss_ratio_client_year_currency — clarify it counts claim-currency rows, not distinct claims (b-033).
* `General Average Share of Incurred` on mv_marine_cargo_loss_ratio_claim_interest — clarify this is the pre-computed GA percentage of total incurred (a-024, b-046).
* `Paid to Incurred Ratio` on mv_marine_cargo_loss_ratio_claims — clarify this is paid / incurred as a 0-1 ratio (x-059).

### Step 2 — Synonyms (3 questions)

Add synonyms so Genie maps natural-language terms to the correct measures:

* 'indemnity paid', 'paid indemnity' → `Paid Indemnity (USD)` on claim_interest (b-003).
* 'paid loss ratio' → computed as Paid Loss / Written Gross Premium; add as synonym or agent instruction (b-004).
* 'paid fees for adjusters and surveyors' → `Paid Fees (USD)` on claim_interest (x-022).

### Step 5 — Expression / FILTER (2 questions)

Teach Genie the MEASURE(...) FILTER (WHERE ...) pattern:

* Unassigned-client premium uses FILTER (WHERE Client Party ID IS NULL) rather than a separate WHERE clause (x-003).
* Open-cover claim listing should include Policy Number in the output (x-054).

### Step 7 — Join fix (7 questions)

Guide Genie to use the correct join keys and cross-table patterns:

* Joins between policy and claims/client_year_currency should use the documented keys; several failures joined on Client Name instead of Client Party ID (a-038, x-031, x-041, x-042).
* Cross-table questions (policy premium + claims paid) need explicit two-CTE join patterns (a-018, a-025, a-034, b-001, b-016).

### Step 9 — Agent instruction (11 questions)

Add agent-level instructions to resolve table-choice and structure ambiguity:

* When a question asks about recoveries by year, aggregate at year level, not by client (b-030).
* When a question mentions 'outstanding reserves as a percentage of premium', compute outstanding/premium, not incurred/premium (b-040).
* 'Share of incurred already paid' should use client_year_currency, not claims (b-045).
* 'Claims in more than one currency' should compare Claim Count (claims) with Claim Count (per Currency) (client_year_currency) (x-004).
* 'Insureds with open claims and their premium' should join claims open count with policy premium (x-005).
* 'Largest expenses incurred' should filter claim_interest WHERE Interest = 'expenses' (x-007).
* 'Expense share of incurred by year' should use interest-level breakdown (x-039).
* 'Top GA clients' should include Client Party ID (x-041).
* 'Has General Average' grouping for claims+incurred should come from the policy table, not claims (x-046).
* 'Claims under open cover [number]' should include Policy Number in output (x-054).
* 'Average indemnity per claim with loss ratio' should use claim_interest for Paid Indemnity (x-055).

## Priority

Steps 1-2 (measure comments and synonyms) are lowest-effort and cover 7 questions. Step 7 (join fixes) covers 7 questions and may require agent instructions. Step 9 (agent instructions) covers 11 questions and is the highest-effort bucket.
