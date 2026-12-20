-- published.claim_interest_financials: one row per (claim_id, currency_code, interest), with claim, client,
-- policy and underwriting year dimensions. incurred = paid_indemnity + paid_fees + outstanding.
-- Gate 1 general_average_definition: is_general_average = (interest = 'general average').
CREATE OR REFRESH MATERIALIZED VIEW claim_interest_financials
COMMENT "Paid indemnity, paid fees, outstanding and incurred per claim, currency and interest (cargo, expenses, general average), rebuilt per participation from Eclipse movements; native and USD."
AS SELECT
  i.claim_id,
  i.broker_claim_number,
  c.client_party_id,
  cl.party_name AS client_name,
  c.policy_id,
  c.policy_number,
  c.underwriting_year,
  i.currency_code,
  i.interest,
  i.is_general_average,
  i.paid_indemnity,
  i.paid_fees,
  i.outstanding,
  i.incurred,
  i.paid_indemnity_usd,
  i.paid_fees_usd,
  i.outstanding_usd,
  i.incurred_usd
FROM ${target_catalog}.${transform_schema}.claim_interest_financial i
JOIN ${target_catalog}.${transform_schema}.claim c ON c.claim_id = i.claim_id
LEFT JOIN ${target_catalog}.${transform_schema}.client cl ON cl.party_id = c.client_party_id;
