-- published.claims_by_client_year_currency: one row per (client_party_id, underwriting_year, currency_code).
-- Reproduces the client incurred claims control (client_id = client_party_id), native amounts.
CREATE OR REFRESH MATERIALIZED VIEW claims_by_client_year_currency
COMMENT "Claim financials per client (party_id), underwriting year and currency: native and USD totals and claim_count. Reconciles to the client incurred claims control."
AS SELECT
  client_party_id,
  any_value(client_name) AS client_name,
  underwriting_year,
  currency_code,
  sum(incurred) AS incurred,
  sum(paid) AS paid,
  sum(outstanding) AS outstanding,
  sum(recovered) AS recovered,
  sum(net_incurred) AS net_incurred,
  sum(incurred_usd) AS incurred_usd,
  sum(paid_usd) AS paid_usd,
  sum(outstanding_usd) AS outstanding_usd,
  sum(recovered_usd) AS recovered_usd,
  sum(net_incurred_usd) AS net_incurred_usd,
  count(DISTINCT claim_id) AS claim_count
FROM claim_financials
GROUP BY client_party_id, underwriting_year, currency_code;
