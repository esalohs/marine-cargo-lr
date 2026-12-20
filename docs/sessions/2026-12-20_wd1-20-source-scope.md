# Session 20 (wave d1): Source inventory and scope proposal

Run 139442061082799, mode edit (allow_execute), branch genie-build-development (checked from `.git/HEAD`). First run (continuation 0, no earlier status file).

## Work

* Profiled all 15 tables in `docs/inputs_report.md` (one system, "Claims and policy sources") with read-only SQL: `DESCRIBE DETAIL`, `information_schema.tables`, one aggregate per table (row count, distinct and null counts per column, date min/max), composite key checks, and `GROUP BY` distributions of low-cardinality columns. No row-level values of name or description columns were read.
* Wrote `docs/scope/proposed_scope.md`: 7 include (`raw.client_party`, `raw.fx_rates`, `raw.pas_policy`, `transform.stg__eclipse_loss`, `published.claim_policy`, `published.loss_claims`, `published.loss_claims_financial_detail`) and 8 exclude (raw Eclipse duplicates the staged copy, `int__*` duplicate staging or the published tables, `claims_stats_*` are existing reports, and 3 QA/test tables). The file also has last-modified dates, a list of duplicates across layers and 7 open questions.

## Key findings for later sessions

* No conveyance column exists. All candidate columns have a single value (`RiskCode = V`, `ClaimType = Cargo`, `risk_covered = CARGO INTERNATIONAL`). This is open question 1 for Gate 1.
* General average is `interest = 'general average'` in `stg__eclipse_loss` (1,342 movements) and `int__eclipse_claims_rebuilt` (223 rows), but only 1 row in `claims_stats_claim_lines`.
* `stg__eclipse_loss` is the only table with both recoveries and `interest`. `loss_claims_financial_detail` (447 rows, all `is_current`, valued 2026-12-20) has current claim financials with recoveries but no `interest`.
* The premium (`pas_policy.gross_premium`) is USD only. Claims are in USD, GBP and EUR. `fx_rates` has 4 rate types; its rates end 2026-11-30.
* Staging has 82 rows fewer than raw (4,471 vs 4,553). The control has 43 clients and `client_party` has 48 parties (3 broker offices).

## Checks

* Every table in `docs/inputs_report.md` appears once with include/exclude and a reason: pass (parsed the file: 15 rows, 15 distinct names, same set as the inputs report).
* Every row count and key comes from a query run in this session: pass.
* No row-level values from sensitive columns: pass (only aggregates and categorical distributions).

## Files

* `docs/scope/proposed_scope.md` (new).

## Requests

None. Sessions 04 and 22 (wave d2) should profile and join the 7 included tables.
