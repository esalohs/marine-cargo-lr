# Session 25 (wave d6): pipeline converge

## Rerun: build run 1048389536213420 (continuation 0)

Status: pass. Branch genie-build-development (checked: .git HEAD); sync at 9e74be8, matching origin (the earlier gate's push problem is resolved).

* Why rerun: build run 1099518326895600 passed this session, but its d6 gate failed only because `git push` was blocked. The d6 gate needs tables written during the current run, so this run deployed and ran the pipeline again rather than only re-validating.
* Attempt 1: `bundle deploy --target dev` changed nothing (1 resource unchanged, 0 files uploaded). `bundle run de_pipeline --target dev --no-wait` started update 22abb83c-1a6c-4df6-adb1-67b2b43dd1cb on pipeline 7be43481-e152-4bf0-a964-66df69f6b28e; it reached COMPLETED in about 60 s. Event log: 148 events, all INFO; all 16 flows COMPLETED. Classified stable; no fixes needed; no self-soak (triggered pipeline, `soak_minutes: 0`).
* Rows by COUNT(*) are the same as in the earlier run (the table below is still correct). Quarantine tables are empty.
* Expectations: 30 reported, 49 failed warn rows (client not_broker_office 3, client global_party_id_unique 2, claim_movement settlement_date_present 44), 0 dropped. These match the design. No expectation changed.
* Files: `data-pipelines/RUN_NOTES.md` updated (final update id, attempt row for this run).
* Checks: bundle validate --strict --target dev OK; bundle deploy OK; update COMPLETED; designed tables have rows. Not checked here: column-by-column comparison with docs/design/pipeline_design.md (the d6 gate checks it).

## Original run: build run 1099518326895600

Run 1099518326895600, branch genie-build-development (checked: .git HEAD), mode converge, continuation 0. Status: pass.

## What happened

* Attempt 1: `bundle deploy --target dev` created `pipelines.de_pipeline` (`[dev ethan_lee] marine_cargo_lr_pipeline`, id 7be43481-e152-4bf0-a964-66df69f6b28e). `bundle run de_pipeline --target dev` started update 37ba2858-9835-42e7-b38e-69e45e1b8368, which reached COMPLETED in about 100 s. Event log: 165 events, all INFO.
* Classified stable on the first attempt; no code fixes were needed. No self-soak: the pipeline is triggered and the manifest sets `soak_minutes: 0`.

## Results

* All 16 datasets (7 transform, 5 quarantine, 4 published) are materialized views in crb_we_marine_uat written by this update; every non-quarantine table has rows (client 48, fx_rate 30,312, policy 219, claim 223, claim_financial 447, claim_movement 4,471, claim_interest_financial 670, claim_financials 447, claims_by_client_year_currency 220, claim_interest_financials 670, policy_loss_ratio 219); quarantine tables are empty.
* Expectations: 30 reported, 49 failed warn rows (client not_broker_office 3, client global_party_id_unique 2, claim_movement settlement_date_present 44), 0 dropped. Matches the Gate 1 design budget exactly. No expectation changed.

## Files and assets

* Created `data-pipelines/RUN_NOTES.md` (final update, rows, expectations, attempts).
* Assets: pipeline 7be43481-e152-4bf0-a964-66df69f6b28e and its 16 datasets (plus the pipeline event log table) in crb_we_marine_uat.dev_ethan_lee_transform / dev_ethan_lee_published.

## Checks

* bundle validate --strict --target dev: Validation OK.
* Update COMPLETED; row counts by COUNT(*) equal flow num_output_rows.
* Not checked here: column-by-column comparison with docs/design/pipeline_design.md (the d6 gate checks designed columns).

## Notes for later sessions

* DESCRIBE HISTORY does not work on these datasets (materialized views); freshness comes from the event log of update 37ba2858-9835-42e7-b38e-69e45e1b8368.
* Session 26 (reconciliation) can read the published tables now.
