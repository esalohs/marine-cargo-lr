-- transform.claim_financial: one row per current financial detail (loss_claims_financial_detail_id),
-- filtered on is_current.
-- Gate 1 fx_rate_type: rate type ${fx_rate_type} (ECLIPSE).
-- Gate 1 fx_rate_date: latest effective_date on or before valued_as_of.
-- Gate 1 recoveries_zero: net_incurred = incurred_total - recovered_total (equals gross today).
-- *_medical and error_details are dropped (always zero / null).
CREATE TEMPORARY VIEW claim_financial_candidates AS
WITH fin AS (
  SELECT
    f.loss_claims_financial_detail_id,
    f.loss_claims_financial_detail_key,
    f.claim_id,
    f.claim_movement_settlement_id,
    f.claim_party_role_relationship_id,
    upper(trim(f.currency_code)) AS currency_code,
    f.valued_as_of,
    f.consistency_grade,
    f.is_inconsistent,
    f.incurred_claim,
    f.incurred_expense,
    f.incurred_total,
    f.paid_claim,
    f.paid_expense,
    f.paid_total,
    f.outstanding_claim,
    f.outstanding_expense,
    f.outstanding_total,
    f.recovered_claim,
    f.recovered_expense,
    f.recovered_total,
    f.incurred_total - f.recovered_total AS net_incurred
  FROM ${source_catalog}.published.loss_claims_financial_detail f
  WHERE f.is_current
),
fx AS (
  SELECT
    fin.loss_claims_financial_detail_id,
    max_by(r.rate_to_usd, r.effective_date) AS fx_rate_to_usd,
    max(r.effective_date) AS fx_rate_date
  FROM fin
  JOIN ${target_catalog}.${transform_schema}.fx_rate r
    ON r.currency_code = fin.currency_code
   AND r.rate_type = '${fx_rate_type}'
   AND r.effective_date <= fin.valued_as_of
  GROUP BY fin.loss_claims_financial_detail_id
),
base AS (
  SELECT
    fin.*,
    CASE WHEN fx.fx_rate_to_usd IS NOT NULL THEN '${fx_rate_type}' END AS fx_rate_type,
    fx.fx_rate_date,
    fx.fx_rate_to_usd,
    fin.incurred_total * fx.fx_rate_to_usd AS incurred_total_usd,
    fin.incurred_claim * fx.fx_rate_to_usd AS incurred_claim_usd,
    fin.incurred_expense * fx.fx_rate_to_usd AS incurred_expense_usd,
    fin.paid_total * fx.fx_rate_to_usd AS paid_total_usd,
    fin.paid_claim * fx.fx_rate_to_usd AS paid_claim_usd,
    fin.paid_expense * fx.fx_rate_to_usd AS paid_expense_usd,
    fin.outstanding_total * fx.fx_rate_to_usd AS outstanding_total_usd,
    fin.outstanding_claim * fx.fx_rate_to_usd AS outstanding_claim_usd,
    fin.outstanding_expense * fx.fx_rate_to_usd AS outstanding_expense_usd,
    fin.recovered_total * fx.fx_rate_to_usd AS recovered_total_usd,
    fin.net_incurred * fx.fx_rate_to_usd AS net_incurred_usd,
    (c.claim_id IS NOT NULL) AS is_claim_resolved
  FROM fin
  LEFT JOIN fx ON fx.loss_claims_financial_detail_id = fin.loss_claims_financial_detail_id
  LEFT JOIN ${target_catalog}.${transform_schema}.claim c ON c.claim_id = fin.claim_id
)
SELECT
  *,
  filter(
    array(
      CASE WHEN NOT is_claim_resolved THEN 'claim_resolves' END,
      CASE WHEN NOT coalesce(currency_code IN ('USD', 'GBP', 'EUR'), false) THEN 'currency_valid' END,
      CASE WHEN fx_rate_to_usd IS NULL THEN 'fx_rate_available' END
    ),
    x -> x IS NOT NULL
  ) AS failed_expectations
FROM base;

CREATE OR REFRESH MATERIALIZED VIEW ${target_catalog}.${transform_schema}.claim_financial (
  CONSTRAINT claim_resolves EXPECT (is_claim_resolved) ON VIOLATION DROP ROW,
  CONSTRAINT currency_valid EXPECT (coalesce(currency_code IN ('USD', 'GBP', 'EUR'), false)) ON VIOLATION DROP ROW,
  CONSTRAINT fx_rate_available EXPECT (fx_rate_to_usd IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT incurred_cross_foots EXPECT (coalesce(abs(incurred_total - paid_total - outstanding_total) <= 0.005, false)),
  CONSTRAINT amounts_non_negative EXPECT (coalesce(incurred_total >= 0 AND paid_total >= 0 AND outstanding_total >= 0 AND recovered_total >= 0, false)),
  CONSTRAINT not_inconsistent EXPECT (NOT coalesce(is_inconsistent, false))
)
COMMENT "One row per current claim financial detail: native amounts in currency_code and USD amounts at the ECLIPSE rate on or before valued_as_of."
AS SELECT * EXCEPT (failed_expectations) FROM claim_financial_candidates;

CREATE OR REFRESH MATERIALIZED VIEW ${target_catalog}.${transform_schema}.claim_financial_quarantine
COMMENT "Claim financial rows rejected by a drop expectation of transform.claim_financial, with the failed expectation names."
AS SELECT * FROM claim_financial_candidates WHERE size(failed_expectations) > 0;
