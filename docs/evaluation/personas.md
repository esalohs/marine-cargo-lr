# Report personas — marine_cargo_loss_ratio (session 18, wave 14)

Independent report simulation. Written from docs/semantics, docs/data_profiles and the source tables only (no docs/tuning, no agent instructions). Each report is asked as one Genie conversation, turns in order. Ground truth per turn: `ground_truth/<report>.sql` (marker `-- turn <id>`), over the original sources in `crb_we_di_dev` with the shared views in `ground_truth/00_base_views.sql`.

Space: `[dev ethan_lee] Marine Cargo Loss Ratio Agent` (01f1fcdf47231666aac1d6c9886a8b73, from docs/deployment/deployment_results.md).

## r1 — Chief Underwriting Officer: portfolio loss ratio review (8 turns)
1. What is the total gross written premium in USD across all policies?
2. And what is the total gross incurred loss in USD?
3. So what is the overall incurred loss ratio?
4. Break the incurred loss ratio down by underwriting year.
5. Which underwriting year has the highest loss ratio?
6. How many claims were there in each underwriting year?
7. What is the claim frequency per policy for each underwriting year?
8. Is the loss ratio net of recoveries any different? Give me the net loss ratio overall.

## r2 — Client relationship manager: account review (8 turns)
1. How many clients have at least one claim?
2. Who are the top 5 clients by incurred loss in USD?
3. What is the incurred loss ratio for each of those top 5 clients?
4. How many claims does the top client have?
5. Show that top client's incurred loss in original currency, by currency.
6. How many clients have an incurred loss ratio above 100%?
7. What is the average claim severity in USD across all claims?
8. How many policies have no claims at all?

## r3 — Claims operations manager: reserves and settlement (8 turns)
1. How many claims are open and how many are closed?
2. What is the total outstanding reserve in USD?
3. Split the outstanding reserve by original currency, in that currency.
4. Which underwriting years do the open claims belong to?
5. What is the total paid loss in USD?
6. Show paid loss in original currency, by currency.
7. What is the average number of days from accident date to close date for closed claims?
8. What share of total incurred loss (USD) has already been paid?

## r4 — Finance analyst: currency and premium (8 turns)
1. What is the total incurred loss for claims in GBP, in original currency?
2. And for EUR?
3. And for USD-denominated claims?
4. Convert incurred loss to USD and show it by original currency.
5. What is the gross written premium by underwriting year?
6. What is the incurred loss ratio for underwriting year 2025?
7. Which single claim has the largest incurred loss in USD, and how much is it?
8. What is the paid loss ratio overall?

## Grading rule (pre-registered)
* pass: the answer's query result contains the ground-truth values (numbers within relative 0.5% or absolute 0.01 for ratios/1.00 for amounts; ratios accepted as fraction or percent; same set of groups for breakdowns, an extra year 2026 with zero or missing accepted).
* partial (0.5): right values for most groups, or right number with the wrong basis stated, or right answer only in text without a query.
* fail: wrong values, no answer, or an error.
* Report score = mean of turn grades; overall = mean over all turns.

General average turns were not included: the GA incurred figure is not reproducible from the source movements (stg__eclipse_loss) with a documented rule, so no trustworthy ground truth could be written.
