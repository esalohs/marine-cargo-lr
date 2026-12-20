# Session 21 — Reconciliation control profiling (wave d1)

## Summary

Profiled the one declared control, `client_incurred_claims` (authoritative CSV, 220 rows, 43 clients, UY 2021-2025, EUR/GBP/USD). All declared keys and measures are present, the key tuple is unique with no nulls, and incurred = paid + outstanding on every row. The control is reproduced from the current sources: 220 of 220 key tuples match within tolerance, and totals per currency are equal.

## Key mapping

* client_id = `crb_we_di_dev.published.loss_claims.client_party_id` (= `raw.client_party.party_id`), 43/43.
* underwriting_year = `year(raw.pas_policy.inception)` via `published.claim_policy.pas_policy_id`, 209/209 (client, UY) pairs; identical to `year(claim_policy.policy_effective_date)`.
* currency_code = `published.loss_claims_financial_detail.currency_code` (native), 3/3.
* Measures = `incurred_total`, `paid_total`, `outstanding_total` where `is_current`; `valued_as_of` = 2026-12-20 = control as_of.
* `raw.eclipse_loss.GlobalClientId` covers only 40/43 clients (1, 2, 4 missing): not a usable key.

## Decisions and notes

* Tolerance read as abs diff <= max(1.0, 0.001 x control value); session 23 should confirm.
* `pdf/` subfolder in the control volume is not a declared control (format csv) and was not profiled.
* Control covers claims financials only (no recoveries, premium, general average).
* Concentration: client 1 holds 86% of incurred and 50,000 of 70,000 outstanding.

## Checks

| Check | Result |
|---|---|
| One profile per declared control | pass |
| Declared keys and measures present | pass |
| Each key mapping has a match rate and SQL | pass |
| No row-level values beyond totals and counts | pass |
| Cross-check: per-currency source totals = control totals (independent query) | pass |

## Files changed

* `docs/reconciliation/controls/client_incurred_claims.md` (created)
* `docs/reconciliation/controls/README.md` (created)

## Requests

None.
