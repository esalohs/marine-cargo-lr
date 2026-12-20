# Mismatches: client_incurred_claims

Session 26 (wave d7), build run 1048389536213420, 2026-12-20. Development data; build check only.

Control: `/Volumes/crb_we_marine_uat/raw/controls/claims/incurred_by_client/incurred_by_client.csv` (authoritative, as_of 2026-12-20, tolerance max(1.0, 0.001 x control)).
Published: `crb_we_marine_uat.dev_ethan_lee_published.claims_by_client_year_currency`.

## Mismatch groups

None.

| Group | Keys | Measure | Cause | Rows involved |
|---|---|---|---|---|
| (none) | 0 | - | - | - |

* Keys compared: 220 control, 220 published, 220 on both sides.
* Mismatched by measure: incurred 0, paid 0, outstanding 0. Largest absolute difference 0.00 on every measure.
* Missing in published: 0. Missing in control: 0.

## Possible causes checked (none apply)

* Quarantined rows: all five quarantine tables are empty (RUN_NOTES.md).
* Unmatched joins: every published key has a non-null client_party_id, underwriting_year and currency_code; no key is outside the control.
* Currency: both sides are native currency (EUR, GBP, USD); per-currency totals are equal.
* Timing against as_of: every claim_financials row has valued_as_of 2026-12-20, equal to the control as_of.
* Rule choice: underwriting_year = year(pas_policy.inception) and client = party_id, as decided at Gate 1; both reproduce the control.

SQL: see `docs/reconciliation/results.md`.
