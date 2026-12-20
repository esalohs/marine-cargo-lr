# Reconciliation results

Session 26 (wave d7), build run 1048389536213420, 2026-12-20. Read-only SQL on serverless. These are build checks on development data, not client results.

Published tables were written by pipeline update `22abb83c-1a6c-4df6-adb1-67b2b43dd1cb` (session 25, this build run). Tolerance per `reviews/decisions.yaml` `control_tolerance_reading`: a measure passes when |control - published| <= max(1.0, 0.001 x |control|); a key matches when all three measures pass. Compared in native currency (the control's currency).

## Summary

| Control | Authority | Published table | Control keys | Published keys | Matched | Mismatched (incurred / paid / outstanding) | Missing in published | Missing in control | Result |
|---|---|---|---|---|---|---|---|---|---|
| client_incurred_claims | authoritative | crb_we_marine_uat.dev_ethan_lee_published.claims_by_client_year_currency | 220 | 220 | 220 | 0 / 0 / 0 | 0 | 0 | pass |

Maximum absolute difference on matched keys: 0.00 for every measure (no key differs at all, so the tolerance was never used). No null keys on either side; (client_id, underwriting_year, currency_code) is unique on both sides.

## client_incurred_claims

Key mapping: control `client_id` = `client_party_id`, `underwriting_year` = `underwriting_year`, `currency_code` = `currency_code`; measures `incurred`, `paid`, `outstanding` = same-named columns.

### Totals (native currency)

| currency_code | Control rows | Published rows | Control clients | Published clients | Control incurred | Published incurred | Control paid | Published paid | Control outstanding | Published outstanding |
|---|---|---|---|---|---|---|---|---|---|---|
| EUR | 63 | 63 | 36 | 36 | 1,225,526.00 | 1,225,526.00 | 1,225,526.00 | 1,225,526.00 | 0.00 | 0.00 |
| GBP | 77 | 77 | 36 | 36 | 1,683,995.00 | 1,683,995.00 | 1,663,995.00 | 1,663,995.00 | 20,000.00 | 20,000.00 |
| USD | 80 | 80 | 38 | 38 | 21,759,473.00 | 21,759,473.00 | 21,709,473.00 | 21,709,473.00 | 50,000.00 | 50,000.00 |
| all (mixed currency, orientation only) | 220 | 220 | 43 | 43 | 24,668,994.00 | 24,668,994.00 | 24,598,994.00 | 24,598,994.00 | 70,000.00 | 70,000.00 |

### Cross-check (second method)

The control was also compared to a fresh aggregate of the claim-level table `crb_we_marine_uat.dev_ethan_lee_published.claim_financials` (447 rows, 223 claims, all `valued_as_of` 2026-12-20 = control `as_of`) grouped by the same keys: 220 keys, 0 only in source, 0 only in control, 220 matched. Same result as the published aggregate.

Note: `claims_by_client_year_currency.claim_count` sums to 224 against 223 distinct claims, because one claim has financial rows in two key tuples (two currencies). This is expected for a per-key count and is not a mismatch.

### Pipeline expectations

From `data-pipelines/RUN_NOTES.md`: 49 warn rows (client not_broker_office 3, client global_party_id_unique 2, claim_movement settlement_date_present 44), 0 dropped, quarantine tables empty. This equals the Gate 1 design budget (`data_quality_budget` accepted), so there are no expectation rejections above the design.

### SQL

Main comparison (full outer join on the three keys):

```sql
WITH c AS (
  SELECT * FROM read_files('/Volumes/crb_we_marine_uat/raw/controls/claims/incurred_by_client/incurred_by_client.csv', format => 'csv', header => true)),
p AS (
  SELECT client_party_id client_id, underwriting_year, currency_code, incurred, paid, outstanding
  FROM crb_we_marine_uat.dev_ethan_lee_published.claims_by_client_year_currency),
j AS (
  SELECT c.incurred ci, c.paid cp, c.outstanding co, p.incurred pi, p.paid pp, p.outstanding po,
         c.client_id IS NOT NULL in_c, p.client_id IS NOT NULL in_p
  FROM c FULL OUTER JOIN p
    ON c.client_id = p.client_id AND c.underwriting_year = p.underwriting_year AND c.currency_code = p.currency_code)
SELECT count(*) total_keys,
  sum(CASE WHEN in_c AND in_p THEN 1 ELSE 0 END) both_sides,
  sum(CASE WHEN in_c AND NOT in_p THEN 1 ELSE 0 END) missing_in_published,
  sum(CASE WHEN in_p AND NOT in_c THEN 1 ELSE 0 END) missing_in_control,
  sum(CASE WHEN in_c AND in_p AND abs(ci - pi) > greatest(1.0, 0.001 * abs(ci)) THEN 1 ELSE 0 END) mm_incurred,
  sum(CASE WHEN in_c AND in_p AND abs(cp - pp) > greatest(1.0, 0.001 * abs(cp)) THEN 1 ELSE 0 END) mm_paid,
  sum(CASE WHEN in_c AND in_p AND abs(co - po) > greatest(1.0, 0.001 * abs(co)) THEN 1 ELSE 0 END) mm_outstanding,
  sum(CASE WHEN in_c AND in_p
            AND abs(ci - pi) <= greatest(1.0, 0.001 * abs(ci))
            AND abs(cp - pp) <= greatest(1.0, 0.001 * abs(cp))
            AND abs(co - po) <= greatest(1.0, 0.001 * abs(co)) THEN 1 ELSE 0 END) matched,
  max(abs(ci - pi)) max_diff_incurred, max(abs(cp - pp)) max_diff_paid, max(abs(co - po)) max_diff_outstanding,
  sum(ci) c_incurred, sum(cp) c_paid, sum(co) c_outstanding,
  sum(pi) p_incurred, sum(pp) p_paid, sum(po) p_outstanding
FROM j
```

Result: total_keys 220, both_sides 220, missing_in_published 0, missing_in_control 0, mm_incurred 0, mm_paid 0, mm_outstanding 0, matched 220, max differences 0.0 / 0.0 / 0.0.

Totals by currency (run on each side):

```sql
SELECT currency_code, count(*) rows, count(DISTINCT client_id) clients,
       sum(incurred) incurred, sum(paid) paid, sum(outstanding) outstanding
FROM read_files('/Volumes/crb_we_marine_uat/raw/controls/claims/incurred_by_client/incurred_by_client.csv', format => 'csv', header => true)
GROUP BY 1;

SELECT currency_code, count(*) rows, count(DISTINCT client_party_id) clients,
       sum(incurred) incurred, sum(paid) paid, sum(outstanding) outstanding
FROM crb_we_marine_uat.dev_ethan_lee_published.claims_by_client_year_currency
GROUP BY ROLLUP(1);
```

Cross-check against claim_financials:

```sql
WITH c AS (
  SELECT * FROM read_files('/Volumes/crb_we_marine_uat/raw/controls/claims/incurred_by_client/incurred_by_client.csv', format => 'csv', header => true)),
s AS (
  SELECT client_party_id client_id, underwriting_year, currency_code,
         sum(incurred) i, sum(paid) p, sum(outstanding) o
  FROM crb_we_marine_uat.dev_ethan_lee_published.claim_financials GROUP BY 1, 2, 3)
SELECT count(*) keys,
  sum(CASE WHEN c.client_id IS NULL THEN 1 ELSE 0 END) only_src,
  sum(CASE WHEN s.client_id IS NULL THEN 1 ELSE 0 END) only_ctl,
  sum(CASE WHEN abs(c.incurred - s.i) <= greatest(1.0, 0.001 * abs(c.incurred))
            AND abs(c.paid - s.p) <= greatest(1.0, 0.001 * abs(c.paid))
            AND abs(c.outstanding - s.o) <= greatest(1.0, 0.001 * abs(c.outstanding)) THEN 1 ELSE 0 END) matched
FROM c FULL OUTER JOIN s
  ON c.client_id = s.client_id AND c.underwriting_year = s.underwriting_year AND c.currency_code = s.currency_code
```

Result: keys 220, only_src 0, only_ctl 0, matched 220.

## Limits

* The control covers claims financials only (incurred, paid, outstanding). It does not test recoveries (0 in the source), USD conversion, premium, general average or the loss ratio.
* The PDF statements in the control volume's `pdf/` folder are not a declared control and were not compared.

Mismatch detail: [mismatches/client_incurred_claims.md](mismatches/client_incurred_claims.md). Gate 2 review: `reviews/gate2-data/round-1/`.
