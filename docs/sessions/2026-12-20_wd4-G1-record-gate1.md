# Session G1 (wave d4): Record Gate 1 answers

Runs: 139442061082799 (blocked), 1099518326895600 (pass). Mode: edit. Current status: pass.

## Run 1099518326895600 (2026-12-20): pass
round-1 is now complete and signed off (approve: true, answered_by ethan.lee@databricks.com, answered_on 2026-12-20, comment "Approved"). reviews/decisions.yaml did not exist; it was created with one decision per answered question (15), in question order, each with source {kind: review, gate: design, round: 1, file: reviews/gate1-design/round-1/questions.yaml}, answered_by/answered_on from sign_off, affects and note where given. source_table_scope answer = the 7 included tables (client_party, fx_rates, pas_policy, stg__eclipse_loss, claim_policy, loss_claims, loss_claims_financial_detail). No cross_system_joins question exists because docs/joins/joins.json has no joins (single source system); nothing to record for it. No joins.json edited.

Key decisions for later sessions (24 onward): conveyance not_available (drop from scope; LocationName may only be exposed as loss_location_type); premium basis = written gross premium USD ("written gross loss ratio", convert incurred to USD first); FX type ECLIPSE, rate on or before valued_as_of (current) / MovementDate (movements); premium client = client of the policy's claims; client = party_id; underwriting year = year(pas_policy.inception); general average from staging interest with participation rebuild; loss ratio USD only; tolerance pass when diff <= max(1.0, 0.001 x control); findings staging_filter, recoveries_zero, data_quality_budget, failed_join_global_client_id accepted.

Checks (this run):
* Git folder on genie-build-development (head 7c42b30), working tree clean before edits: pass.
* questions.yaml validates against review_questions.schema.json (SDK 0.1.9 wheel); every question and confirm_list item answered; choice answers are listed options; no data_gap answered provided: pass.
* reviews/decisions.yaml re-read from disk validates against decisions.schema.json (with date format check) and erd._ledger_problems returns none; 15 entries matching the 15 question ids: pass.

Files: reviews/decisions.yaml (created).

## Earlier run 139442061082799: blocked

## Result
Awaiting Gate 1 review: reviews/gate1-design/round-1/questions.yaml.

The latest (and only) round is round-1. It is not complete and not signed off, so per plan G task 1 nothing was changed; reviews/decisions.yaml was not touched.

## Checks
* Git folder on branch genie-build-development (head d02cd3a), not main: pass.
* Latest round: reviews/gate1-design/round-1 (no other rounds).
* sign_off.approve, answered_by, answered_on: all null.
* All 15 questions have answer null, including each of the 15 items of the source_table_scope confirm_list.

## Open items (all unanswered)
* source_table_scope (confirm_list, 15 tables: 7 include, 8 exclude recommended)
* failed_join_global_client_id (finding)
* conveyance (data_gap: needs a location or proceed decision)
* premium_basis (data_gap)
* fx_rate_type (choice, recommended ECLIPSE)
* fx_rate_date (choice)
* premium_client_attribution (choice)
* client_grain (choice)
* underwriting_year (choice)
* general_average_definition (choice)
* loss_ratio_currency (choice)
* control_tolerance_reading (choice)
* staging_filter (finding)
* recoveries_zero (finding)
* data_quality_budget (finding)
* sign_off (approve, answered_by, answered_on)

## Next
The owner answers round-1 (for example with `wtw-agentic-de review`), sets sign_off.approve: true, then resumes the build from wave d4 so G1 records the answers in reviews/decisions.yaml.

## Files
None changed (this summary and the status file only).
