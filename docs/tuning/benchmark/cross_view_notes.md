# Cross-view benchmark notes (session 10c, wave 6)

Date checked: 2026-12-21. File: `docs/tuning/benchmark/cross_view.yml` (62 questions, ids x-001 to x-062).

## Method

* Every question needs two or more of the four metric views. Each view is aggregated on its own with `MEASURE()` in a CTE, and the aggregated CTEs are joined on shared dimensions: Underwriting Year, Client Party ID, Policy Number, Broker Claim Number or Original Currency. Metric views are never joined at source grain, so premium does not fan out against claim rows.
* Policy-view CTEs keyed on Client Party ID filter `IS NOT NULL`, because the 10 policies without claims have no client id.
* Tokens `${target_catalog}.${target_schema}` were rendered as `crb_we_marine_uat.dev_ethan_lee_published` (docs/registration/resolved_target.json) for checking only. The YAML keeps the tokens.
* Every expected_sql ran read-only on warehouse `9b2a4bf687b0b607` through the Statement Execution API. Each one also ran on serverless `spark.sql`, and all succeeded there too.
* Spot check: x-011 (gross incurred USD by year across all 4 views) ties out exactly for 2021 to 2025, for example 2024 = 1,468,494.77 in every view. 2026 has premium but no claims.

## Statement results

| id | state | rows | statement_id |
| --- | --- | --- | --- |
| x-001 | SUCCEEDED | 6 | 01f1fce1-c5e1-1090-9819-83b863bce581 |
| x-002 | SUCCEEDED | 6 | 01f1fce1-c6a7-1de6-86f8-c34ae9878f03 |
| x-003 | SUCCEEDED | 6 | 01f1fce1-c760-1085-a599-16ef352987e5 |
| x-004 | SUCCEEDED | 6 | 01f1fce1-c807-1239-94d1-37c368db6c88 |
| x-005 | SUCCEEDED | 6 | 01f1fce1-c894-16e7-b2f8-94ff509f15a2 |
| x-006 | SUCCEEDED | 10 | 01f1fce1-c94d-186c-b49f-02da7401c60c |
| x-007 | SUCCEEDED | 43 | 01f1fce1-c9de-1a29-b1f9-cfc501a70482 |
| x-008 | SUCCEEDED | 3 | 01f1fce1-ca70-127d-9790-717978b47d1c |
| x-009 | SUCCEEDED | 3 | 01f1fce1-cb16-1ebb-8594-a6d2ef6da6f3 |
| x-010 | SUCCEEDED | 5 | 01f1fce1-cbb5-1a05-b5ca-8bb5701504f2 |
| x-011 | SUCCEEDED | 6 | 01f1fce1-cc46-109c-9c4f-005bf2cb677a |
| x-012 | SUCCEEDED | 15 | 01f1fce1-cd1d-1988-9d4b-137417573c4f |
| x-013 | SUCCEEDED | 1 | 01f1fce1-cda5-12ec-bf74-50b559f08924 |
| x-014 | SUCCEEDED | 6 | 01f1fce1-ce2f-10ba-9d63-bebc7f5110f8 |
| x-015 | SUCCEEDED | 10 | 01f1fce1-ced8-1940-97e2-ff2b4a6052c0 |
| x-016 | SUCCEEDED | 2 | 01f1fce1-cf60-1f2a-81df-812b5b9cab7d |
| x-017 | SUCCEEDED | 1 | 01f1fce1-d000-155d-84a3-dd6173e63e76 |
| x-018 | SUCCEEDED | 2 | 01f1fce1-d097-1ee8-8da7-ba3830caa6ef |
| x-019 | SUCCEEDED | 6 | 01f1fce1-d140-1043-93af-6fd48e00f8be |
| x-020 | SUCCEEDED | 6 | 01f1fce1-d1e7-1dfd-a6a2-d1775b5fe072 |
| x-021 | SUCCEEDED | 6 | 01f1fce1-d297-1c43-89e5-e38c35c7aca9 |
| x-022 | SUCCEEDED | 5 | 01f1fce1-d33c-1a60-b053-7fce7723f01c |
| x-023 | SUCCEEDED | 6 | 01f1fce1-d3e4-177b-b82f-3297f9db4875 |
| x-024 | SUCCEEDED | 6 | 01f1fce1-d498-1805-a054-e21d72e431ce |
| x-025 | SUCCEEDED | 2 | 01f1fce1-d529-17ef-9593-4e41f2abdc21 |
| x-026 | SUCCEEDED | 5 | 01f1fce1-d5be-1073-926e-6580d8821943 |
| x-027 | SUCCEEDED | 3 | 01f1fce1-d654-1bfc-9633-9b29042cb448 |
| x-028 | SUCCEEDED | 1 | 01f1fce1-d6da-1dd3-87bd-49747eee9691 |
| x-029 | SUCCEEDED | 6 | 01f1fce1-d75d-1369-8ae9-4f195e31129f |
| x-030 | SUCCEEDED | 6 | 01f1fce1-d7ed-128c-b5af-8adcc742329b |
| x-031 | SUCCEEDED | 6 | 01f1fce1-d872-1c20-b167-c2ec3c4f4b8b |
| x-032 | SUCCEEDED | 1 | 01f1fce1-d8fb-14b8-9b92-d8a1ca9d88b5 |
| x-033 | SUCCEEDED | 3 | 01f1fce1-d9a7-1b0b-9595-536fb4892917 |
| x-034 | SUCCEEDED | 3 | 01f1fce1-da33-1c83-98e9-05fa93745dcd |
| x-035 | SUCCEEDED | 3 | 01f1fce1-dabd-19d8-b0b8-c0fb75649c7b |
| x-036 | SUCCEEDED | 3 | 01f1fce1-db44-1a2c-ae98-1f153e3e9f02 |
| x-037 | SUCCEEDED | 3 | 01f1fce1-dbd3-1ffd-bc5b-d4411b10f516 |
| x-038 | SUCCEEDED | 3 | 01f1fce1-dc61-134f-ba5d-038aede9e9c1 |
| x-039 | SUCCEEDED | 6 | 01f1fce1-dce5-1c85-8ebc-b67ab9d350c1 |
| x-040 | SUCCEEDED | 6 | 01f1fce1-dd6a-1c99-ae88-8d1e5bfb313b |
| x-041 | SUCCEEDED | 10 | 01f1fce1-de03-1a46-aac6-a3611f0203d7 |
| x-042 | SUCCEEDED | 5 | 01f1fce1-de8c-12e3-aecf-922e82e01b73 |
| x-043 | SUCCEEDED | 1 | 01f1fce1-df25-143b-b465-5b3749e8fa8c |
| x-044 | SUCCEEDED | 3 | 01f1fce1-dfb4-18b2-8471-cfe659fa2b4b |
| x-045 | SUCCEEDED | 1 | 01f1fce1-e032-1cb6-8aa3-e5e057d8b947 |
| x-046 | SUCCEEDED | 1 | 01f1fce1-e0cd-107c-9da6-d9ec6c07f090 |
| x-047 | SUCCEEDED | 1 | 01f1fce1-e150-1de6-9938-133232291e9e |
| x-048 | SUCCEEDED | 1 | 01f1fce1-e1c5-1f79-8c2f-714bb4bf4cbb |
| x-049 | SUCCEEDED | 6 | 01f1fce1-e25a-12d6-954d-a700efc70cbb |
| x-050 | SUCCEEDED | 5 | 01f1fce1-e2e2-1b30-968e-737daff72149 |
| x-051 | SUCCEEDED | 5 | 01f1fce1-e374-1606-9c2e-a0237582dc28 |
| x-052 | SUCCEEDED | 1 | 01f1fce1-e413-1309-9dcc-c6d5c7a3a0d7 |
| x-053 | SUCCEEDED | 2 | 01f1fce1-e4be-1d35-9cd9-6d596b178950 |
| x-054 | SUCCEEDED | 110 | 01f1fce1-e556-1840-a4f1-06b33f634cf9 |
| x-055 | SUCCEEDED | 6 | 01f1fce1-e5ea-1983-b7b9-bf49b2a4baea |
| x-056 | SUCCEEDED | 6 | 01f1fce1-e686-11b5-993e-309e5721c2ca |
| x-057 | SUCCEEDED | 8 | 01f1fce1-e72c-1953-a0fa-b5b0e1478d2f |
| x-058 | SUCCEEDED | 10 | 01f1fce1-e7c4-1353-9142-dba6a13150ad |
| x-059 | SUCCEEDED | 43 | 01f1fce1-e87c-1359-8da1-1ffa63f56232 |
| x-060 | SUCCEEDED | 5 | 01f1fce1-e914-1707-93bb-9be2411d7d1d |
| x-061 | SUCCEEDED | 43 | 01f1fce2-0f7a-15cf-bb09-11fa8bf5f5e5 |
| x-062 | SUCCEEDED | 6 | 01f1fce2-102c-1d23-aa86-256eac2def23 |

## benchmark.coverage (SDK 0.1.9, this file alone)

Run as `benchmark.coverage(load_questions(cross_view.yml), ontology-metric-views/metric_views/marine_cargo_loss_ratio)`.

* total 62, cross_view 62, cross_view_share 1.0
* per_view: claim_interest 24, claims 41, client_year_currency 20, policy 42 (all at least 12)
* type_mix: cross_view 61, filter 1
* every measure and every dimension of all 4 views is tagged at least once (no zero entries in per_measure or per_dimension)
* problems reported: `62 questions; need at least 100` and `question types not used: simple, breakdown, time, ratio, synonym, edge`. Both are combined-set gates. Files 10a (`a-`) and 10b (`b-`) supply the single-view questions and the other question types. With 62 cross-view questions here, the combined set meets the 25% cross-view share for any combined total up to 248.
