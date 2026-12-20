-- transform.claim_movement: one row per Eclipse movement (LossId), from stg__eclipse_loss as is
-- (Gate 1 staging_filter: the 82 raw rows the staging view excludes stay excluded).
-- Claim through BrokerClaimNumber = claim.broker_claim_number; policy through PASPolicyId = policy.policy_id.
-- Gate 1 fx_rate_date: latest ${fx_rate_type} rate on or before MovementDate.
-- part_id = LossKey element 5, mv_id = element 6, interest = last element (lower, trimmed).
-- Always-null columns dropped: IncidentEndDate, CATStartdate, CATEnddate, lloydscatastrophecode, Error_Details.
CREATE TEMPORARY VIEW claim_movement_candidates AS
WITH mv AS (
  SELECT
    s.* EXCEPT (IncidentEndDate, CATStartdate, CATEnddate, lloydscatastrophecode, Error_Details, part_id, mv_id, interest, CurrencyCode),
    upper(trim(s.CurrencyCode)) AS currency_code,
    split(s.LossKey, '\\|')[4] AS part_id,
    split(s.LossKey, '\\|')[5] AS mv_id,
    lower(trim(element_at(split(s.LossKey, '\\|'), -1))) AS interest
  FROM ${source_catalog}.transform.stg__eclipse_loss s
),
fx AS (
  SELECT
    mv.LossId,
    max_by(r.rate_to_usd, r.effective_date) AS fx_rate_to_usd,
    max(r.effective_date) AS fx_rate_date
  FROM mv
  JOIN ${target_catalog}.${transform_schema}.fx_rate r
    ON r.currency_code = mv.currency_code
   AND r.rate_type = '${fx_rate_type}'
   AND r.effective_date <= mv.MovementDate
  GROUP BY mv.LossId
),
base AS (
  SELECT
    mv.*,
    c.claim_id,
    p.policy_id,
    CASE WHEN fx.fx_rate_to_usd IS NOT NULL THEN '${fx_rate_type}' END AS fx_rate_type,
    fx.fx_rate_date,
    fx.fx_rate_to_usd
  FROM mv
  LEFT JOIN fx ON fx.LossId = mv.LossId
  LEFT JOIN ${target_catalog}.${transform_schema}.claim c ON c.broker_claim_number = mv.BrokerClaimNumber
  LEFT JOIN ${target_catalog}.${transform_schema}.policy p ON p.policy_id = mv.PASPolicyId
)
SELECT
  *,
  filter(
    array(
      CASE WHEN claim_id IS NULL THEN 'claim_resolves' END,
      CASE WHEN policy_id IS NULL THEN 'policy_resolves' END,
      CASE WHEN NOT coalesce(interest IN ('cargo', 'expenses', 'general average'), false) THEN 'interest_valid' END,
      CASE WHEN NOT coalesce(currency_code IN ('USD', 'GBP', 'EUR'), false) THEN 'currency_valid' END,
      CASE WHEN NOT coalesce(MovementDate <= current_date(), false) THEN 'movement_not_future' END,
      CASE WHEN fx_rate_to_usd IS NULL THEN 'fx_rate_available' END
    ),
    x -> x IS NOT NULL
  ) AS failed_expectations
FROM base;

CREATE OR REFRESH MATERIALIZED VIEW ${target_catalog}.${transform_schema}.claim_movement (
  CONSTRAINT claim_resolves EXPECT (claim_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT policy_resolves EXPECT (policy_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT interest_valid EXPECT (coalesce(interest IN ('cargo', 'expenses', 'general average'), false)) ON VIOLATION DROP ROW,
  CONSTRAINT currency_valid EXPECT (coalesce(currency_code IN ('USD', 'GBP', 'EUR'), false)) ON VIOLATION DROP ROW,
  CONSTRAINT movement_not_future EXPECT (coalesce(MovementDate <= current_date(), false)) ON VIOLATION DROP ROW,
  CONSTRAINT fx_rate_available EXPECT (fx_rate_to_usd IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT settlement_date_present EXPECT (ActualSettlementDate IS NOT NULL),
  CONSTRAINT not_inconsistent EXPECT (coalesce(IsInconsistent = 0, false))
)
COMMENT "One row per Eclipse claim movement (LossId) with claim_id, policy_id, interest, participation (part_id), movement version (mv_id) and the ECLIPSE rate on or before MovementDate."
AS SELECT * EXCEPT (failed_expectations) FROM claim_movement_candidates;

CREATE OR REFRESH MATERIALIZED VIEW ${target_catalog}.${transform_schema}.claim_movement_quarantine
COMMENT "Claim movement rows rejected by a drop expectation of transform.claim_movement, with the failed expectation names."
AS SELECT * FROM claim_movement_candidates WHERE size(failed_expectations) > 0;
