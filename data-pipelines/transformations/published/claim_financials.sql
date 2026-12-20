-- published.claim_financials: one row per current claim financial detail (loss_claims_financial_detail_id),
-- with claim, client (party_id), policy and underwriting year dimensions; native and USD measures.
-- Gate 1 conveyance = not_available: no conveyance column (loss_location_type is not conveyance).
-- has_general_average: the claim has a 'general average' row in claim_interest_financial with a non-zero amount.
CREATE OR REFRESH MATERIALIZED VIEW claim_financials
COMMENT "One row per current claim financial detail. Native amounts are in currency_code; *_usd use the ECLIPSE rate on or before valued_as_of. net_incurred = incurred - recovered."
AS WITH ga AS (
  SELECT claim_id, true AS has_general_average
  FROM ${target_catalog}.${transform_schema}.claim_interest_financial
  WHERE is_general_average AND incurred <> 0
  GROUP BY claim_id
)
SELECT
  f.loss_claims_financial_detail_id,
  f.claim_id,
  c.broker_claim_number,
  c.claim_status_code,
  c.client_party_id,
  cl.party_name AS client_name,
  c.policy_id,
  c.policy_number,
  c.underwriting_year,
  f.currency_code,
  c.loss_location_type,
  coalesce(ga.has_general_average, false) AS has_general_average,
  f.valued_as_of,
  f.fx_rate_type,
  f.fx_rate_date,
  f.fx_rate_to_usd,
  f.incurred_total AS incurred,
  f.paid_total AS paid,
  f.outstanding_total AS outstanding,
  f.recovered_total AS recovered,
  f.net_incurred,
  f.incurred_total_usd AS incurred_usd,
  f.paid_total_usd AS paid_usd,
  f.outstanding_total_usd AS outstanding_usd,
  f.recovered_total_usd AS recovered_usd,
  f.net_incurred_usd
FROM ${target_catalog}.${transform_schema}.claim_financial f
JOIN ${target_catalog}.${transform_schema}.claim c ON c.claim_id = f.claim_id
LEFT JOIN ${target_catalog}.${transform_schema}.client cl ON cl.party_id = c.client_party_id
LEFT JOIN ga ON ga.claim_id = f.claim_id;
