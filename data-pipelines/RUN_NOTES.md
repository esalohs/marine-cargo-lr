# Run notes: de_pipeline (dev)

Session 25, wave d6, build run 1099518326895600, 2026-12-20.

* Pipeline: `[dev ethan_lee] marine_cargo_lr_pipeline`, id `7be43481-e152-4bf0-a964-66df69f6b28e` (created by this session's first `bundle deploy --target dev`).
* Final update: `37ba2858-9835-42e7-b38e-69e45e1b8368`, state COMPLETED (about 100 s). Event log for the update: 165 events, all INFO (no WARN or ERROR).
* Catalog `crb_we_marine_uat`; all datasets are materialized views written by this update.

## Rows per table

| Table | Rows |
| --- | --- |
| dev_ethan_lee_transform.client | 48 |
| dev_ethan_lee_transform.fx_rate | 30,312 |
| dev_ethan_lee_transform.policy | 219 |
| dev_ethan_lee_transform.claim | 223 |
| dev_ethan_lee_transform.claim_financial | 447 |
| dev_ethan_lee_transform.claim_movement | 4,471 |
| dev_ethan_lee_transform.claim_interest_financial | 670 |
| dev_ethan_lee_transform.fx_rate_quarantine | 0 |
| dev_ethan_lee_transform.policy_quarantine | 0 |
| dev_ethan_lee_transform.claim_quarantine | 0 |
| dev_ethan_lee_transform.claim_financial_quarantine | 0 |
| dev_ethan_lee_transform.claim_movement_quarantine | 0 |
| dev_ethan_lee_published.claim_financials | 447 |
| dev_ethan_lee_published.claims_by_client_year_currency | 220 |
| dev_ethan_lee_published.claim_interest_financials | 670 |
| dev_ethan_lee_published.policy_loss_ratio | 219 |

Counts from `SELECT COUNT(*)` after the update; they equal the update's `num_output_rows` per flow.

## Expectations (from the event log `flow_progress.data_quality`)

30 expectations reported. Failed records against the design budget (README.md data-quality-budget):

| Table | Expectation | Action | Failed (actual) | Passed | Designed |
| --- | --- | --- | --- | --- | --- |
| client | not_broker_office | warn | 3 | 45 | 3 |
| client | global_party_id_unique | warn | 2 | 46 | 2 |
| claim_movement | settlement_date_present | warn | 44 | 4,427 | 44 |
| every other expectation | | | 0 | | 0 |
| total | | | 49 failed (warn), 0 dropped | | 49 warn, 0 dropped |

Actual counts match the design exactly; no differences to carry to Gate 2. No expectation was changed. The manifest sets no `max_failed_records` / `max_dropped_records` budget, so none was enforced.

## Attempts

| n | Update | Result | Errors | Fix |
| --- | --- | --- | --- | --- |
| 1 | 37ba2858-9835-42e7-b38e-69e45e1b8368 | stable | none | none |
