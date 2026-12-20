# Control profile: client_incurred_claims

| Field | Value |
|---|---|
| Path | `/Volumes/crb_we_marine_uat/raw/controls/claims/incurred_by_client/incurred_by_client.csv` |
| Format | csv (header row) |
| Authority | authoritative (ground truth for Gate 2) |
| Declared keys | client_id, underwriting_year, currency_code |
| Declared measures | incurred, paid, outstanding |
| Currency | native (original currency per row) |
| As of | 2026-12-20 |
| Tolerance | relative 0.001, absolute 1.0 |
| Profiled | 2026-12-20, session 21 (wave d1), read-only `read_files` |

## Structure

* Files: 1 CSV (7,941 bytes) in the control folder. The folder also has a `pdf/` subfolder, which is not declared as a control in `de_sources.json` (format `csv` only) and was not profiled.
* Rows: 220. `_rescued_data` is null on every row (no malformed rows).
* Inferred types (`read_files`, header, schema inference):

| Column | Type | Nulls |
|---|---|---|
| client_id | int | 0 |
| underwriting_year | int | 0 |
| currency_code | string | 0 |
| incurred | double | 0 |
| paid | double | 0 |
| outstanding | double | 0 |

Every declared key and measure exists in the file. No data gap.

## Keys

* (client_id, underwriting_year, currency_code) is unique: 220 distinct tuples for 220 rows. No nulls in any key.
* client_id: 43 distinct. 41 clients have more than one currency.
* underwriting_year: 2021 to 2025 (all before the as_of date 2026-12-20).
* currency_code: EUR, GBP, USD.

## Measure checks

* Cross-foot `incurred = paid + outstanding` holds on all 220 rows (0 rows off by more than 0.005).
* No negative values in any measure.
* One client (client_id 4) has a single row with all three measures zero.

## Totals (native currency, summed across currencies only for orientation)

Overall (mixed currency, not meaningful as money; use per-currency totals): incurred 24,668,994; paid 24,598,994; outstanding 70,000.

By currency_code:

| currency_code | rows | clients | incurred | paid | outstanding |
|---|---|---|---|---|---|
| EUR | 63 | 36 | 1,225,526 | 1,225,526 | 0 |
| GBP | 77 | 36 | 1,683,995 | 1,663,995 | 20,000 |
| USD | 80 | 38 | 21,759,473 | 21,709,473 | 50,000 |

By underwriting_year (mixed currency):

| underwriting_year | rows | incurred | paid | outstanding |
|---|---|---|---|---|
| 2021 | 43 | 20,973,490 | 20,973,490 | 0 |
| 2022 | 43 | 662,563 | 662,563 | 0 |
| 2023 | 44 | 979,397 | 979,397 | 0 |
| 2024 | 45 | 1,265,432 | 1,195,432 | 70,000 |
| 2025 | 45 | 788,112 | 788,112 | 0 |

By client_id (first key; mixed currency, totals only):

* 43 clients. Rows per client: 1 (client 4), 6 (client 2), 13 (client 1), 5 for each of the 40 clients 2000-2039.
* Concentration: client 1 holds 21,238,230 incurred (86% of the mixed-currency total) and 50,000 of the 70,000 outstanding; client 2 holds 437,630 incurred and the other 20,000 outstanding. Clients 2000-2039 range from 22,693 to 201,898 incurred each, all fully paid (outstanding 0).
* The full per-client totals are reproducible with: `SELECT client_id, count(*), sum(incurred), sum(paid), sum(outstanding) FROM read_files('<path>', format => 'csv', header => true) GROUP BY 1`.

## Key mapping to sources

Match rates are on the full set of distinct control keys (the control is small, so no sampling was needed).

| Control key | Source table.column | Distinct control values | Matched | Match rate |
|---|---|---|---|---|
| client_id | crb_we_di_dev.published.loss_claims.client_party_id | 43 | 43 | 100% |
| client_id | crb_we_di_dev.raw.client_party.party_id | 43 | 43 | 100% |
| client_id | crb_we_di_dev.raw.eclipse_loss.GlobalClientId | 43 | 40 | 93% (clients 1, 2, 4 absent) |
| (client_id, underwriting_year) | loss_claims.client_party_id + year(raw.pas_policy.inception) via published.claim_policy.pas_policy_id | 209 | 209 | 100% |
| (client_id, underwriting_year) | loss_claims.client_party_id + year(published.claim_policy.policy_effective_date) | 209 | 209 | 100% |
| currency_code | crb_we_di_dev.published.loss_claims_financial_detail.currency_code | 3 | 3 | 100% |
| (client_id, underwriting_year, currency_code) | aggregate of loss_claims_financial_detail (is_current) below | 220 | 220 | 100%; 220 of 220 within tolerance on all three measures; source has 220 key tuples (no extra source keys) |

Recommended mapping: client_id = `loss_claims.client_party_id` (equivalently `client_party.party_id`); underwriting_year = `year(pas_policy.inception)` (identical to `year(claim_policy.policy_effective_date)` on every claim: 0 claims differ); currency_code = `loss_claims_financial_detail.currency_code` (native); incurred / paid / outstanding = `incurred_total` / `paid_total` / `outstanding_total` with `is_current = true`. Source `valued_as_of` for current rows is 2026-12-20 on all 447 rows, equal to the control as_of. All current financial rows join to a claim (0 orphans).

`eclipse_loss.GlobalClientId` is not a full mapping for client_id (3 of 43 missing), so do not key the reconciliation on it.

### SQL used

Control view (`ctl`):

```sql
SELECT * FROM read_files('/Volumes/crb_we_marine_uat/raw/controls/claims/incurred_by_client/incurred_by_client.csv', format => 'csv', header => true)
```

Single-key match rate (same pattern for each source column):

```sql
SELECT count(*) n, sum(CASE WHEN s.k IS NOT NULL THEN 1 ELSE 0 END) matched
FROM (SELECT DISTINCT client_id k FROM ctl) c
LEFT JOIN (SELECT DISTINCT client_party_id k FROM crb_we_di_dev.published.loss_claims) s ON c.k = s.k
```

(client_id, underwriting_year) match rate:

```sql
WITH s AS (
  SELECT DISTINCT lc.client_party_id client_id, year(pp.inception) uy
  FROM crb_we_di_dev.published.loss_claims lc
  JOIN crb_we_di_dev.published.claim_policy cp ON lc.claim_policy_id = cp.claim_policy_id
  JOIN crb_we_di_dev.raw.pas_policy pp ON cp.pas_policy_id = pp.policy_id)
SELECT count(*) n, sum(CASE WHEN s.client_id IS NOT NULL THEN 1 ELSE 0 END) matched
FROM (SELECT DISTINCT client_id, underwriting_year FROM ctl) c
LEFT JOIN s ON c.client_id = s.client_id AND c.underwriting_year = s.uy
```

Full key and measure reproduction:

```sql
WITH src AS (
  SELECT lc.client_party_id client_id, year(pp.inception) underwriting_year, f.currency_code,
         sum(f.incurred_total) incurred, sum(f.paid_total) paid, sum(f.outstanding_total) outstanding
  FROM crb_we_di_dev.published.loss_claims_financial_detail f
  JOIN crb_we_di_dev.published.loss_claims lc ON f.claim_id = lc.claim_id
  JOIN crb_we_di_dev.published.claim_policy cp ON lc.claim_policy_id = cp.claim_policy_id
  JOIN crb_we_di_dev.raw.pas_policy pp ON cp.pas_policy_id = pp.policy_id
  WHERE f.is_current
  GROUP BY 1, 2, 3)
SELECT count(*) n,
       sum(CASE WHEN s.client_id IS NOT NULL THEN 1 ELSE 0 END) matched,
       sum(CASE WHEN s.client_id IS NOT NULL
                 AND abs(c.incurred - s.incurred) <= greatest(1.0, 0.001 * abs(c.incurred))
                 AND abs(c.paid - s.paid) <= greatest(1.0, 0.001 * abs(c.paid))
                 AND abs(c.outstanding - s.outstanding) <= greatest(1.0, 0.001 * abs(c.outstanding))
            THEN 1 ELSE 0 END) within_tol,
       (SELECT count(*) FROM src) src_keys
FROM ctl c
LEFT JOIN src s ON c.client_id = s.client_id AND c.underwriting_year = s.underwriting_year AND c.currency_code = s.currency_code
```

Result: n 220, matched 220, within_tol 220, src_keys 220. Source totals equal the control totals exactly (incurred 24,668,994.00; paid 24,598,994.00; outstanding 70,000.00; 43 clients).

## Notes for design (session 23) and reconciliation

* The rule above reproduces the control within tolerance today on the current source tables. The pipeline's published grain should keep client_party_id, underwriting year from PAS inception and native currency so this control can be checked directly.
* Tolerance is interpreted as within-tolerance if the absolute difference is at most max(absolute 1.0, relative 0.001 x control value). Session 23 should confirm this reading (it is not stated in `de_sources.json`).
* The control reflects claims financials only; it does not cover recoveries, premium or general average, so it cannot validate net-of-recoveries or loss-ratio measures.
* Undeclared PDF statements in `pdf/` are out of scope for this control profile.
