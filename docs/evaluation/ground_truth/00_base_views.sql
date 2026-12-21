-- Session 18 ground truth: shared session-scoped temporary views over the ORIGINAL source tables
-- (crb_we_di_dev), not the published tables or metric views. Read-only: temporary views only.
-- Rules (from docs/semantics, docs/data_profiles): current valuation only (is_current), USD = native * ECLIPSE
-- rate_to_usd (latest effective_date on or before valued_as_of 2026-12-20), underwriting year = year(pas_policy.inception),
-- premium = pas_policy.gross_premium (USD, written gross premium; no earned premium exists), net = incurred - recovered.

-- turn base_fx
CREATE OR REPLACE TEMPORARY VIEW gt_fx AS
SELECT currency_code, rate_to_usd
FROM crb_we_di_dev.raw.fx_rates
WHERE rate_type = 'ECLIPSE' AND effective_date <= DATE'2026-12-20'
QUALIFY row_number() OVER (PARTITION BY currency_code ORDER BY effective_date DESC) = 1;

-- turn base_policy
CREATE OR REPLACE TEMPORARY VIEW gt_policy AS
SELECT policy_id, policy_number, year(inception) AS uw_year, gross_premium AS premium_usd
FROM crb_we_di_dev.raw.pas_policy;

-- turn base_claims
CREATE OR REPLACE TEMPORARY VIEW gt_claims AS
SELECT c.claim_id, c.client_party_id, cp.party_name AS client_name, c.claim_status_code,
       c.accident_date, c.close_date, p.policy_id, p.uw_year
FROM crb_we_di_dev.published.loss_claims c
JOIN crb_we_di_dev.published.claim_policy cl ON cl.claim_policy_id = c.claim_policy_id
JOIN gt_policy p ON p.policy_id = cl.pas_policy_id
LEFT JOIN crb_we_di_dev.raw.client_party cp ON cp.party_id = c.client_party_id;

-- turn base_fin
CREATE OR REPLACE TEMPORARY VIEW gt_fin AS
SELECT c.*, f.currency_code, f.incurred_total, f.paid_total, f.outstanding_total, f.recovered_total,
       f.incurred_total * x.rate_to_usd AS incurred_usd,
       f.paid_total * x.rate_to_usd AS paid_usd,
       f.outstanding_total * x.rate_to_usd AS outstanding_usd,
       (f.incurred_total - f.recovered_total) * x.rate_to_usd AS net_incurred_usd
FROM crb_we_di_dev.published.loss_claims_financial_detail f
JOIN gt_fx x ON x.currency_code = f.currency_code
JOIN gt_claims c ON c.claim_id = f.claim_id
WHERE f.is_current;

-- turn base_client_policy
CREATE OR REPLACE TEMPORARY VIEW gt_client_policy AS
SELECT DISTINCT client_party_id, client_name, policy_id FROM gt_claims;
