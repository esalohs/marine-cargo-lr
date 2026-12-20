-- transform.fx_rate: one row per (currency_code, rate_type, effective_date); all four rate types kept.
-- The published tables use the rate type in ${fx_rate_type} (Gate 1 fx_rate_type: ECLIPSE).
CREATE TEMPORARY VIEW fx_rate_candidates AS
SELECT
  upper(trim(currency_code)) AS currency_code,
  upper(trim(rate_type)) AS rate_type,
  effective_date,
  rate_to_usd,
  filter(
    array(CASE WHEN NOT coalesce(rate_to_usd > 0, false) THEN 'rate_positive' END),
    x -> x IS NOT NULL
  ) AS failed_expectations
FROM ${source_catalog}.raw.fx_rates;

CREATE OR REFRESH MATERIALIZED VIEW ${target_catalog}.${transform_schema}.fx_rate (
  CONSTRAINT rate_positive EXPECT (coalesce(rate_to_usd > 0, false)) ON VIOLATION DROP ROW,
  CONSTRAINT usd_rate_is_one EXPECT (coalesce(currency_code <> 'USD' OR rate_to_usd = 1, false)) ON VIOLATION FAIL UPDATE
)
COMMENT "Daily FX rates to USD (USD per one native unit) by currency, rate type and effective date. Pick the latest effective_date on or before the amount's date."
AS SELECT * EXCEPT (failed_expectations) FROM fx_rate_candidates;

CREATE OR REFRESH MATERIALIZED VIEW ${target_catalog}.${transform_schema}.fx_rate_quarantine
COMMENT "FX rate rows rejected by a drop expectation of transform.fx_rate, with the failed expectation names."
AS SELECT * FROM fx_rate_candidates WHERE size(failed_expectations) > 0;
