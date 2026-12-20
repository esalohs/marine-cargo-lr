-- transform.claim: one row per claim, claim_id. Client through loss_claims.client_party_id (not
-- Eclipse GlobalClientId: Gate 1 failed_join_global_client_id).
-- Gate 1 conveyance = not_available: no conveyance column. LocationName is exposed only as
-- loss_location_name / loss_location_type (transit route vs storage location), never as conveyance.
-- Always-null columns dropped: claimant_name, litigation_description, error_details.
-- has_general_average is derived in published.claim_financials (it depends on claim_interest_financial,
-- which depends on this table).
CREATE TEMPORARY VIEW claim_candidates AS
WITH loc AS (
  SELECT
    BrokerClaimNumber AS broker_claim_number,
    max_by(LocationName, struct(MovementDate, LastUpdatedDate)) AS loss_location_name
  FROM ${source_catalog}.transform.stg__eclipse_loss
  GROUP BY BrokerClaimNumber
),
base AS (
  SELECT
    lc.claim_id,
    lc.claim_key,
    lc.broker_claim_number,
    lc.carrier_claim_number,
    lc.loss_id,
    lc.lob_id,
    lc.risk_location_id,
    lc.data_source_instance_id,
    lc.claim_scope_code,
    lc.claim_status_code,
    lc.cause_of_loss_code,
    lc.coverage_type,
    lc.description,
    lc.consistency_grade,
    lc.is_inconsistent,
    lc.is_litigation,
    lc.accident_date,
    lc.close_date,
    lc.client_party_id,
    lc.claim_policy_id,
    p.policy_id,
    p.policy_number,
    p.underwriting_year,
    p.policy_effective_date,
    p.policy_expiration_date,
    loc.loss_location_name,
    CASE
      WHEN loc.loss_location_name IS NULL THEN NULL
      WHEN loc.loss_location_name RLIKE '(?i) to ' THEN 'transit route'
      ELSE 'storage location'
    END AS loss_location_type,
    (cl.party_id IS NOT NULL) AS is_client_resolved
  FROM ${source_catalog}.published.loss_claims lc
  LEFT JOIN ${target_catalog}.${transform_schema}.client cl ON cl.party_id = lc.client_party_id
  LEFT JOIN ${target_catalog}.${transform_schema}.policy p ON p.claim_policy_id = lc.claim_policy_id
  LEFT JOIN loc ON loc.broker_claim_number = lc.broker_claim_number
)
SELECT
  *,
  filter(
    array(
      CASE WHEN NOT is_client_resolved THEN 'client_resolves' END,
      CASE WHEN policy_id IS NULL THEN 'policy_resolves' END
    ),
    x -> x IS NOT NULL
  ) AS failed_expectations
FROM base;

CREATE OR REFRESH MATERIALIZED VIEW ${target_catalog}.${transform_schema}.claim (
  CONSTRAINT client_resolves EXPECT (is_client_resolved) ON VIOLATION DROP ROW,
  CONSTRAINT policy_resolves EXPECT (policy_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT accident_within_policy EXPECT (coalesce(accident_date BETWEEN policy_effective_date AND policy_expiration_date, false)),
  CONSTRAINT close_after_accident EXPECT (close_date IS NULL OR coalesce(close_date >= accident_date, false))
)
COMMENT "One row per claim (claim_id) with its client (party_id), policy and underwriting year. No conveyance (not available in any source); loss_location_type classifies LocationName as transit route or storage location."
AS SELECT * EXCEPT (failed_expectations) FROM claim_candidates;

CREATE OR REFRESH MATERIALIZED VIEW ${target_catalog}.${transform_schema}.claim_quarantine
COMMENT "Claim rows rejected by a drop expectation of transform.claim, with the failed expectation names."
AS SELECT * FROM claim_candidates WHERE size(failed_expectations) > 0;
