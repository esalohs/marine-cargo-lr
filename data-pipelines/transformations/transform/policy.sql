-- transform.policy: one row per policy, policy_id. pas_policy joined one_to_one to claim_policy on
-- pas_policy_id = policy_id.
-- Gate 1 underwriting_year: year(pas_policy.inception).
-- Gate 1 premium_client_attribution: client_party_id = the client of the policy's claims
-- (loss_claims.client_party_id); policies without claims get null. pas_policy.client_name is not used
-- (it names a broker office).
CREATE TEMPORARY VIEW policy_candidates AS
WITH claim_client AS (
  SELECT
    claim_policy_id,
    min(client_party_id) AS client_party_id,
    count(DISTINCT client_party_id) AS claim_client_count
  FROM ${source_catalog}.published.loss_claims
  GROUP BY claim_policy_id
),
base AS (
  SELECT
    p.policy_id,
    p.policy_number,
    cp.claim_policy_id,
    p.inception,
    p.expiration,
    year(p.inception) AS underwriting_year,
    cp.policy_effective_date,
    cp.policy_expiration_date,
    cc.client_party_id,
    coalesce(cc.claim_client_count, 0) AS claim_client_count,
    p.insured_name,
    p.risk_covered,
    p.hereto_share_pct,
    p.gross_premium,
    upper(trim(p.currency_code)) AS currency_code
  FROM ${source_catalog}.raw.pas_policy p
  LEFT JOIN ${source_catalog}.published.claim_policy cp ON cp.pas_policy_id = p.policy_id
  LEFT JOIN claim_client cc ON cc.claim_policy_id = cp.claim_policy_id
)
SELECT
  *,
  filter(
    array(
      CASE WHEN claim_policy_id IS NULL THEN 'has_claim_policy' END,
      CASE WHEN inception IS NULL THEN 'inception_not_null' END,
      CASE WHEN NOT coalesce(gross_premium >= 0, false) THEN 'premium_non_negative' END
    ),
    x -> x IS NOT NULL
  ) AS failed_expectations
FROM base;

CREATE OR REFRESH MATERIALIZED VIEW ${target_catalog}.${transform_schema}.policy (
  CONSTRAINT has_claim_policy EXPECT (claim_policy_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT inception_not_null EXPECT (inception IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT premium_non_negative EXPECT (coalesce(gross_premium >= 0, false)) ON VIOLATION DROP ROW,
  CONSTRAINT premium_currency_usd EXPECT (coalesce(currency_code = 'USD', false)),
  CONSTRAINT expiry_after_inception EXPECT (coalesce(expiration >= inception, false)),
  CONSTRAINT effective_date_is_inception EXPECT (coalesce(policy_effective_date = inception, false))
)
COMMENT "One row per policy (policy_id). underwriting_year = year(inception). client_party_id = the client of the policy's claims (null for policies without claims). gross_premium is written gross premium in currency_code (USD)."
AS SELECT * EXCEPT (failed_expectations) FROM policy_candidates;

CREATE OR REFRESH MATERIALIZED VIEW ${target_catalog}.${transform_schema}.policy_quarantine
COMMENT "Policy rows rejected by a drop expectation of transform.policy, with the failed expectation names."
AS SELECT * FROM policy_candidates WHERE size(failed_expectations) > 0;
