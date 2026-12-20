# Session 24 (wave d5): pipeline authoring

Run 1099518326895600, branch genie-build-development, mode edit, continuation 0. Status: pass.

## What was built

`data-pipelines/` is a Declarative Automation Bundle (`marine_cargo_lr-data-pipelines`) with one Lakeflow
Spark Declarative Pipeline: resource key `de_pipeline`, name `marine_cargo_lr_pipeline` (dev:
`[dev ethan_lee] marine_cargo_lr_pipeline`), serverless, triggered, default publishing mode, SQL.

* Transform schema (`dev_ethan_lee_transform`): client, fx_rate, policy, claim, claim_financial, claim_movement,
  claim_interest_financial, plus quarantine tables fx_rate_quarantine, policy_quarantine, claim_quarantine,
  claim_financial_quarantine, claim_movement_quarantine.
* Published schema (`dev_ethan_lee_published`): claim_financials, claims_by_client_year_currency,
  claim_interest_financials, policy_loss_ratio.
* All 30 design expectations with the design's actions; README.md maps each Gate 1 decision to code and has
  the data-quality-budget section (49 warn rows expected, 0 dropped).
* Catalogs come from bundle variables; real values in the gitignored `.databricks/bundle/dev/variable-overrides.json`.

## Checks

* `databricks bundle validate --strict --target dev`: Validation OK. Resolved config shows catalog
  crb_we_marine_uat, schemas dev_ethan_lee_transform / dev_ethan_lee_published, source catalog crb_we_di_dev,
  name `[dev ethan_lee] marine_cargo_lr_pipeline`, serverless, continuous false.
* Not run (out of scope for this session): deploy, dry run, pipeline update. SQL is unexecuted; session 25
  deploys and runs it.

## Deviations and assumptions

* has_general_average is computed in published.claim_financials, not transform.claim (dependency cycle).
* gross_premium_usd = gross_premium when currency_code = 'USD', else null (no premium FX date in design).
* claim_interest_financials USD = the rebuild applied to each movement amount times its movement-date rate.
* loss_location_type = 'transit route' when LocationName contains ' to ', else 'storage location'.
* Source schema names (raw, transform, published) are fixed; only the source catalog is a variable.
* Helper columns kept in transform tables: is_client_resolved, is_claim_resolved, global_party_id_party_count,
  claim_client_count.
* claim_movement assumes stg__eclipse_loss carries part_id, mv_id and interest columns (excluded, then
  re-derived from LossKey).

## Next

Session 25: deploy the bundle, run a dry run and an update, and replace the budget with the actual counts.
