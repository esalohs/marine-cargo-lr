-- transform.client: one row per party, party_id (Gate 1 client_grain: a client is party_id, as the control).
-- global_party_id is kept as an attribute only, never a join key (Gate 1 failed_join_global_client_id).
-- No drop rule, so no client_quarantine table (design: created only if a drop rule is added).
CREATE OR REFRESH MATERIALIZED VIEW ${target_catalog}.${transform_schema}.client (
  CONSTRAINT party_id_not_null EXPECT (party_id IS NOT NULL) ON VIOLATION FAIL UPDATE,
  CONSTRAINT not_broker_office EXPECT (NOT coalesce(is_broker_office, false)),
  CONSTRAINT global_party_id_unique EXPECT (global_party_id_party_count = 1)
)
COMMENT "One row per client party (party_id). party_name is sensitive. global_party_id is an attribute only, not a join key."
AS SELECT
  party_id,
  global_party_id,
  trim(party_name) AS party_name,
  is_broker_office,
  count(*) OVER (PARTITION BY global_party_id) AS global_party_id_party_count
FROM ${source_catalog}.raw.client_party;
