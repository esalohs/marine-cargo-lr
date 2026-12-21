# Tuning Plan 03

Iteration 2 evaluation: eval run `01f1fcf4936313c1bd787592cc907ae6`.

Tuning accuracy: 77.2% (88/114). Holdout accuracy (numbers only): 84.6% (33/39).

26 tuning-split questions failed. 20 persistent from plan 02. 6 regressions.

## Delta from iteration 1

| Category | Count |
|---|---|
| Fixed (now pass) | 6: b-020, b-035, b-046, b-050, x-009, x-042 |
| Regressed (now fail) | 6: a-018, a-024, a-034, x-031, x-047, x-054 |
| Persistent | 20 |
| Net tuning change | 0 (88/114 both iterations) |
| Net holdout change | +1 (33/39 vs 32/39) |

## Regression analysis

The 3 single-view regressions (a-018, a-024, a-034) are on claim_interest. The Gross Incurred Loss (USD) comment was updated with filter guidance for expenses/cargo; this may have confused Genie on questions that do NOT filter by interest. Proposed fix: narrow the comment to avoid interfering with non-filtered queries.

The 3 cross-view regressions (x-031, x-047, x-054) may be caused by the CTE instruction forcing Genie to restructure queries it was generating correctly before. Proposed fix: soften the instruction to "prefer" CTE pattern rather than "never query two metric views in a single SELECT".

## Category summary

| Category | Count |
|---|---|
| Join issue (cross-view) | 15 |
| Regression (comment interference) | 3 |
| Regression (instruction interference) | 3 |
| Ambiguity / structure | 3 |
| Filter/edge | 1 |
| Missing concept (cross-view) | 1 |

## Proposed fixes

### Step 1 — Revert/narrow Gross Incurred Loss comment (3 regressions) — APPLIED

* Narrow the Gross Incurred Loss (USD) comment on claim_interest: remove the leading "For 'expenses incurred'..." guidance from the measure comment and move it to the Interest dimension comment only (where it already exists). The measure comment should not steer Genie toward filtering when the question does not ask for a filter. (a-018, a-024, a-034)
* **Outcome:** Applied in iteration 3. Comment narrowed to base definition. a-018 and a-024 fixed. a-034 still failing (Genie still selects wrong columns for top-10 GA incurred breakdown).

### Step 9 — Soften cross-view instruction (3 regressions) — APPLIED

* Change "Never query two metric views in a single SELECT" to "When combining measures from two metric views, prefer aggregating each in its own CTE grouped by the shared key, then joining the CTEs. Avoid querying two metric views in a single ungrouped SELECT." This preserves guidance while allowing Genie flexibility for simpler cross-view queries. (x-031, x-047, x-054)
* **Outcome:** Applied in iteration 3. x-031 and x-054 fixed. x-047 still failing. x-042 regressed (was passing in iteration 2). Holdout dropped 1 question (33→32).

### Step 10 — Example SQL for persistent cross-view failures (up to 3 examples) — NOT APPLIED (deferred to plan 04)

After steps 1 and 9 are evaluated, if persistent cross-view failures remain, add up to 3 example SQL for the most common cross-view patterns:

* Pattern: Interest breakdown as share of premium (x-012, x-055, x-056): CTE on claim_interest grouped by Underwriting Year + Interest, CTE on policy grouped by Underwriting Year, join on Underwriting Year.
* Pattern: Paid/outstanding from claims alongside premium (x-014, x-029, x-030, x-041): CTE on claims/claim_interest by Underwriting Year, CTE on policy by Underwriting Year, join and divide.
* Pattern: Policy-number cross-view join with date filter (x-032, x-048): CTE on policy with date filter, CTE on claims by Policy Number, join on Policy Number.

Step 10 requires exhaustion records; they are present from iterations 1-2 for all persistent failures.

## Exhaustion records

For step 9 (soften instruction) on regressions:
```json
{"question_id": "x-031", "category": "Regression", "tried": [{"step": 1, "iteration": 1, "result": "not applicable: single-view dimensions"}, {"step": 7, "iteration": 1, "result": "not applicable"}, {"step": 9, "iteration": 2, "result": "regressed: CTE instruction too strict"}]}
{"question_id": "x-047", "category": "Regression", "tried": [{"step": 1, "iteration": 1, "result": "still failing"}, {"step": 7, "iteration": 1, "result": "still failing"}, {"step": 8, "iteration": 2, "result": "not applicable: concept is loss ratio, already a measure"}, {"step": 9, "iteration": 2, "result": "regressed: CTE instruction changed working query structure"}]}
{"question_id": "x-054", "category": "Regression", "tried": [{"step": 1, "iteration": 1, "result": "not applicable"}, {"step": 7, "iteration": 1, "result": "not applicable"}, {"step": 9, "iteration": 2, "result": "regressed: CTE instruction changed working query structure"}]}
```

For step 1 (revert comment) on regressions:
```json
{"question_id": "a-018", "category": "Regression", "tried": [{"step": 1, "iteration": 2, "result": "regressed: expenses/cargo filter guidance in Gross Incurred Loss comment interfered with non-filter query"}]}
{"question_id": "a-024", "category": "Regression", "tried": [{"step": 1, "iteration": 2, "result": "regressed: same comment change interfered with breakdown by Interest"}]}
{"question_id": "a-034", "category": "Regression", "tried": [{"step": 1, "iteration": 2, "result": "regressed: same comment change; top 10 by GA incurred now selects wrong columns"}]}
```

For step 10 (example SQL) on persistent cross-view failures, all have exhaustion records from iterations 1-2 showing steps 1, 7 (iteration 1), steps 1/8/9 (iteration 2) tried.

## Priority

Fix the 6 regressions first (step 1 revert + step 9 soften). Then evaluate. If the 20 persistent cross-view failures remain, the step 10 example SQL patterns are the last lever before the asymptote check.
