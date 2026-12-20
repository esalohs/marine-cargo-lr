# Session 28 (wave d7): profile the published tables

Run 1048389536213420, branch genie-build-development (checked with runGit status: on branch, clean), mode edit, continuation 0. Status: pass.

## What was done

* Followed plan 28 with the `ontology-deep-eda` skill (Genie Code user skill), read-only SQL on serverless.
* Tables: the 4 published materialized views in `crb_we_marine_uat.dev_ethan_lee_published` (claim_financials 447 rows, claim_interest_financials 670, claims_by_client_year_currency 220, policy_loss_ratio 219), written by pipeline update 22abb83c-1a6c-4df6-adb1-67b2b43dd1cb (session 25). Pipeline-internal objects in the schema (`__materialization_mat_*` backing tables, `event_log_*`) are not published tables and were not profiled.
* Per table: column null rate and exact distinct counts, top values for categorical columns, min/max/sum for measures, grain test (pattern C, 0 duplicates on each declared key), lineage and usage counts (system tables available), freshness from the pipeline event log (DESCRIBE HISTORY does not apply to materialized views).
* Joins: 6 candidate joins checked with pattern G plus D/D2. 4 many_to_one (claim tables -> policy_loss_ratio on policy_id; claim tables -> claims_by_client_year_currency on client, year, currency), 2 many_to_many (do not use). Attributes agree across tables; incurred_usd totals agree (25,233,969.99) across all 4 tables.

## Findings for session 05 (metric view synthesis)

* No vessel/voyage conveyance column in the published layer; `claim_financials.loss_location_type` (transit route / storage location) is the only conveyance-like attribute.
* Recoveries are 0 everywhere: net equals gross.
* Premium is written gross premium, USD only, at policy grain in `policy_loss_ratio`; take premium only from there (claim-table joins fan out). One policy carries 25,000,000 of the 136,000,000 premium. 10 policies have no claims and a null client.
* `is_general_average` is true on a zero-amount row for every claim; only 1 claim has non-zero general average (91,000 USD).
* `claims_by_client_year_currency.claim_count` double counts a claim with 2 currencies (sum 224 vs 223 claims).
* `client_name` treated as sensitive (values withheld).

## Files

* Created `docs/data_profiles/published/claim_financials.md`, `claim_interest_financials.md`, `claims_by_client_year_currency.md`, `policy_loss_ratio.md`, `data_model_summary.md`.
* No `joins.json` for the published layer: not required by plan 28 or the d7 gate.

## Checks

* One profile per published table: pass (4 of 4).
* Every join row has verified_cardinality and query_used: pass (6 of 6).
* No row-level values from sensitive columns: pass (client_name values withheld).
* Read-only SQL, no Git writes: pass.

## Requests

None.
