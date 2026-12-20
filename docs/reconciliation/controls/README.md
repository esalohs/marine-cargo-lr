# Reconciliation controls

Controls declared in `project.yaml` (via `docs/plans/de_sources.json`), profiled by session 21 (wave d1) on 2026-12-20.

| Control | Profile | Format | Authority | Tolerance | Rows | Key mapping | Reproduced from source |
|---|---|---|---|---|---|---|---|
| client_incurred_claims | [client_incurred_claims.md](client_incurred_claims.md) | csv | authoritative | relative 0.001, absolute 1.0 | 220 | client_id = loss_claims.client_party_id (100%); underwriting_year = year(pas_policy.inception) (100%); currency_code = loss_claims_financial_detail.currency_code (100%) | yes: 220/220 key tuples within tolerance |

Data gaps: none (every declared key and measure is present).
