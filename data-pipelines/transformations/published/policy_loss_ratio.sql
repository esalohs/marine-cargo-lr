-- published.policy_loss_ratio: one row per policy (policy_id), USD only (Gate 1 loss_ratio_currency).
-- Gate 1 premium_basis = proceed_without: written gross premium (USD) is the denominator; the written
-- gross loss ratio = sum(incurred_usd) / sum(gross_premium_usd) is computed in metric views, not stored.
-- Claim financials are aggregated to the policy before joining premium (no premium fan-out).
-- client_party_id is null for policies without claims (Gate 1 premium_client_attribution).
CREATE OR REFRESH MATERIALIZED VIEW policy_loss_ratio
COMMENT "One row per policy: written gross premium (USD) and USD incurred, net incurred and general average incurred of its claims. Loss ratio = incurred_usd / gross_premium_usd, computed at query time."
AS WITH cf AS (
  SELECT
    policy_id,
    sum(incurred_usd) AS incurred_usd,
    sum(net_incurred_usd) AS net_incurred_usd,
    count(DISTINCT claim_id) AS claim_count
  FROM claim_financials
  GROUP BY policy_id
),
ga AS (
  SELECT policy_id, sum(incurred_usd) AS general_average_incurred_usd
  FROM claim_interest_financials
  WHERE is_general_average
  GROUP BY policy_id
)
SELECT
  p.policy_id,
  p.policy_number,
  p.underwriting_year,
  p.client_party_id,
  cl.party_name AS client_name,
  p.inception,
  p.expiration,
  CASE WHEN p.currency_code = 'USD' THEN p.gross_premium END AS gross_premium_usd,
  coalesce(cf.incurred_usd, 0) AS incurred_usd,
  coalesce(cf.net_incurred_usd, 0) AS net_incurred_usd,
  coalesce(ga.general_average_incurred_usd, 0) AS general_average_incurred_usd,
  coalesce(cf.claim_count, 0) AS claim_count
FROM ${target_catalog}.${transform_schema}.policy p
LEFT JOIN cf ON cf.policy_id = p.policy_id
LEFT JOIN ga ON ga.policy_id = p.policy_id
LEFT JOIN ${target_catalog}.${transform_schema}.client cl ON cl.party_id = p.client_party_id;
