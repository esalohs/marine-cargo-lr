-- transform.claim_interest_financial: one row per (claim_id, currency_code, interest).
-- Gate 1 general_average_definition: interest = 'general average' in the Eclipse staging rows, rebuilt
-- per participation (part_id) and summed per claim, currency and interest:
--   paid_indemnity = sum over participations of abs(sum(PaidIndemnity)), interest <> 'expenses';
--   paid_fees      = sum over participations of abs(sum(PaidFees)) after removing duplicated fee rows
--                    (same claim, currency, participation and MovementDate, amount within 0.05, kept on
--                    the earliest-ranked interest: expenses, then other, then cargo; ties by interest name);
--   outstanding    = OutstandingClaim + OutStandingFees on the latest movement of each participation
--                    (latest MovementDate, LastUpdatedDate, mv_id per claim, currency and part_id).
-- USD amounts apply the same rebuild to each movement amount times its own fx_rate_to_usd.
-- No drop rule, so no quarantine table.
CREATE TEMPORARY VIEW claim_interest_movements AS
SELECT
  claim_id,
  BrokerClaimNumber AS broker_claim_number,
  currency_code,
  interest,
  part_id,
  mv_id,
  MovementDate,
  LastUpdatedDate,
  PaidIndemnity,
  PaidFees,
  OutstandingClaim,
  OutStandingFees,
  fx_rate_to_usd
FROM ${target_catalog}.${transform_schema}.claim_movement;

CREATE OR REFRESH MATERIALIZED VIEW ${target_catalog}.${transform_schema}.claim_interest_financial (
  CONSTRAINT outstanding_non_negative EXPECT (coalesce(outstanding >= 0, true))
)
COMMENT "Paid indemnity, paid fees and outstanding per claim, currency and interest (cargo, expenses, general average), rebuilt per participation from Eclipse movements; native and USD."
AS WITH ind_part AS (
  SELECT
    claim_id, currency_code, interest, part_id,
    sum(PaidIndemnity) AS net,
    sum(PaidIndemnity * fx_rate_to_usd) AS net_usd
  FROM claim_interest_movements
  WHERE interest <> 'expenses' AND PaidIndemnity IS NOT NULL
  GROUP BY ALL
),
ind AS (
  SELECT claim_id, currency_code, interest,
    sum(abs(net)) AS paid_indemnity,
    sum(abs(net_usd)) AS paid_indemnity_usd
  FROM ind_part
  GROUP BY ALL
),
fee_rows AS (
  SELECT
    *,
    CASE interest WHEN 'expenses' THEN 0 WHEN 'cargo' THEN 2 ELSE 1 END AS fee_rank
  FROM claim_interest_movements
  WHERE coalesce(PaidFees, 0) <> 0
),
fee_dedup AS (
  SELECT a.*
  FROM fee_rows a
  LEFT ANTI JOIN fee_rows b
    ON b.claim_id = a.claim_id
   AND b.currency_code = a.currency_code
   AND b.part_id = a.part_id
   AND b.MovementDate = a.MovementDate
   AND abs(b.PaidFees - a.PaidFees) <= 0.05
   AND (b.fee_rank < a.fee_rank OR (b.fee_rank = a.fee_rank AND b.interest < a.interest))
),
fee_part AS (
  SELECT
    claim_id, currency_code, interest, part_id,
    sum(PaidFees) AS net,
    sum(PaidFees * fx_rate_to_usd) AS net_usd
  FROM fee_dedup
  GROUP BY ALL
),
fee AS (
  SELECT claim_id, currency_code, interest,
    sum(abs(net)) AS paid_fees,
    sum(abs(net_usd)) AS paid_fees_usd
  FROM fee_part
  GROUP BY ALL
),
latest AS (
  SELECT
    *,
    max(struct(MovementDate, LastUpdatedDate, mv_id)) OVER (PARTITION BY claim_id, currency_code, part_id) AS latest_key
  FROM claim_interest_movements
),
os AS (
  SELECT claim_id, currency_code, interest,
    sum(coalesce(OutstandingClaim, 0) + coalesce(OutStandingFees, 0)) AS outstanding,
    sum((coalesce(OutstandingClaim, 0) + coalesce(OutStandingFees, 0)) * fx_rate_to_usd) AS outstanding_usd
  FROM latest
  WHERE struct(MovementDate, LastUpdatedDate, mv_id) = latest_key
  GROUP BY ALL
),
keys AS (
  SELECT DISTINCT claim_id, broker_claim_number, currency_code, interest
  FROM claim_interest_movements
)
SELECT
  k.claim_id,
  k.broker_claim_number,
  k.currency_code,
  k.interest,
  (k.interest = 'general average') AS is_general_average,
  coalesce(ind.paid_indemnity, 0) AS paid_indemnity,
  coalesce(fee.paid_fees, 0) AS paid_fees,
  coalesce(os.outstanding, 0) AS outstanding,
  coalesce(ind.paid_indemnity, 0) + coalesce(fee.paid_fees, 0) + coalesce(os.outstanding, 0) AS incurred,
  coalesce(ind.paid_indemnity_usd, 0) AS paid_indemnity_usd,
  coalesce(fee.paid_fees_usd, 0) AS paid_fees_usd,
  coalesce(os.outstanding_usd, 0) AS outstanding_usd,
  coalesce(ind.paid_indemnity_usd, 0) + coalesce(fee.paid_fees_usd, 0) + coalesce(os.outstanding_usd, 0) AS incurred_usd
FROM keys k
LEFT JOIN ind USING (claim_id, currency_code, interest)
LEFT JOIN fee USING (claim_id, currency_code, interest)
LEFT JOIN os USING (claim_id, currency_code, interest);
