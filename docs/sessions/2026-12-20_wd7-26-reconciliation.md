# Session 26 (wave d7): reconciliation and Gate 2 review package

Build run 1048389536213420, mode edit (allow_execute), continuation 0. Branch genie-build-development (checked: .git HEAD). Status: pass. No Git commands run.

## What was done

* Compared the one declared control, `client_incurred_claims` (authoritative CSV, as_of 2026-12-20), to `crb_we_marine_uat.dev_ethan_lee_published.claims_by_client_year_currency` (written by session 25's update 22abb83c-1a6c-4df6-adb1-67b2b43dd1cb), by (client_id = client_party_id, underwriting_year, currency_code) with tolerance max(1.0, 0.001 x control) per measure (decision `control_tolerance_reading`).
* Result: 220 control keys, 220 published keys, 220 matched; 0 mismatched on incurred, paid or outstanding; 0 missing on either side; max difference 0.00. Per-currency totals equal (EUR / GBP / USD).
* Second method: fresh aggregate of `claim_financials` (447 rows, 223 claims, valued_as_of 2026-12-20) by the same keys: 220 / 220 matched, 0 extra keys.
* `claim_count` sums to 224 vs 223 distinct claims: one claim spans two key tuples. Expected; not a mismatch.
* Expectations (RUN_NOTES.md): 49 warn, 0 dropped, equal to the accepted Gate 1 budget; no rejections above design, so no expectation finding.
* Gate 2 round 1 (no earlier gate2-data round existed): two `finding` questions (accept reconciliation result; accept control coverage limits: USD, recoveries, premium, general average and loss ratio are not covered by any control), all answers and sign_off null.

## Files

* docs/reconciliation/results.md (per-control summary, totals, SQL)
* docs/reconciliation/mismatches/client_incurred_claims.md (no mismatch groups; causes checked)
* reviews/gate2-data/round-1/README.md
* reviews/gate2-data/round-1/questions.yaml

## Checks

* Reconciliation SQL ran: pass (220/220).
* Cross-check vs claim_financials: pass (220/220).
* questions.yaml parses as YAML; gate data, round 1, 2 questions, every answer null, sign_off null: pass.
* No bundle YAML touched, so no bundle validate.

## Notes for later sessions

* The PDF statements under the control volume's `pdf/` folder are not a declared control and were not compared.
* No requests for other sessions.
