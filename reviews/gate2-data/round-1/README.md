# Gate 2 (data) review, round 1

Build run 1048389536213420, session 26 (wave d7), 2026-12-20. Answer `questions.yaml` (every answer is `null` until you fill it), then sign off. These numbers come from development data and are build checks, not client results.

## Summary

* One control, `client_incurred_claims` (authoritative): 220 of 220 keys match the published table `crb_we_marine_uat.dev_ethan_lee_published.claims_by_client_year_currency` exactly (differences 0.00 on incurred, paid and outstanding). No keys missing on either side. Totals agree per currency (EUR 1,225,526.00; GBP 1,683,995.00; USD 21,759,473.00 incurred).
* A second check against the claim-level `claim_financials` table gives the same 220 / 220.
* Pipeline expectations: 49 warn rows, 0 dropped, quarantine empty; equal to the Gate 1 data quality budget. No expectation rejections above the design.

Detail and SQL: `docs/reconciliation/results.md`; mismatch analysis: `docs/reconciliation/mismatches/client_incurred_claims.md` (no mismatch groups).

## Questions

### reconciliation-result

There are no mismatch groups, so there is no per-mismatch finding. The single `finding` asks you to accept the reconciliation result as the Gate 2 data check.

### control-coverage

The control checks native-currency incurred, paid and outstanding only. It does not test USD conversion, recoveries (0 in the source), premium, general average or the written gross loss ratio. Accept, or name a control to add before Gate 3.

## Sign-off

Set `sign_off.approve` to `true` (or `false` with a comment) with your name and date.
