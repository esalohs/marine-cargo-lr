# Cross-System Join Proofs — marine_cargo_lr

Session 22 (wave d2), run 139442061082799, 2026-12-20. Data form: `docs/joins/joins.json` (same content).

## Result: no cross-system joins

`docs/plans/de_sources.json` declares one source system, **Claims and policy sources** (schemas `crb_we_di_dev.raw`, `crb_we_di_dev.transform`, `crb_we_di_dev.published`). All 7 tables marked include in `docs/scope/proposed_scope.md` belong to it, so there is no pair of included tables from different systems. The SDK join rule (`joins.rule_problems`) treats a join between tables of the same system as `within_system`; those joins are owned by session 04 (`docs/data_profiles/joins.json`).

| left | right | keys | normalisation | match_rate | left_orphans | right_orphans | cardinality | query_used |
|---|---|---|---|---|---|---|---|---|
| (none: one declared source system) | | | | | | | | |

`joins.json` therefore has an empty `joins` list and lists the 7 included tables.

## Included tables (verified in this session)

Row counts and primary keys from one exact query per table on the full table (`count(*)`, `count(DISTINCT key)`, rows with a null key part):

| table | role | primary key | rows | distinct keys | null keys |
|---|---|---|---|---|---|
| crb_we_di_dev.raw.client_party | dimension | party_id | 48 | 48 | 0 |
| crb_we_di_dev.raw.fx_rates | reference | currency_code, rate_type, effective_date | 30,312 | 30,312 | 0 |
| crb_we_di_dev.raw.pas_policy | dimension | policy_id | 219 | 219 | 0 |
| crb_we_di_dev.transform.stg__eclipse_loss | fact | LossId | 4,471 | 4,471 | 0 |
| crb_we_di_dev.published.claim_policy | bridge | claim_policy_id | 219 | 219 | 0 |
| crb_we_di_dev.published.loss_claims | dimension | claim_id | 223 | 223 | 0 |
| crb_we_di_dev.published.loss_claims_financial_detail | fact | loss_claims_financial_detail_id | 447 | 447 | 0 |

Query (per table, key columns substituted):

```sql
SELECT count(*) n, count(DISTINCT <key columns>) d,
       sum(CASE WHEN <each key column> IS NOT NULL THEN 0 ELSE 1 END) nulls
FROM <table>
```

## Notes for design (session 23)

* The tables come from different operational origins (Eclipse claims movements, PAS policies, client parties, FX rates), but the project declares them as one system. Joins between them (for example `loss_claims.claim_policy_id` to `claim_policy`, `claim_policy.pas_policy_id` to `pas_policy.policy_id`, `loss_claims.client_party_id` to `client_party.party_id`, claim currency to `fx_rates`) are `within_system` and are measured by session 04, not here.
* Session 21 already measured the control key mappings. `client_id` maps 43/43 to `loss_claims.client_party_id` and `client_party.party_id`. `raw.eclipse_loss.GlobalClientId` maps only 40/43 (clients 1, 2, 4 absent), so it should not be used as a client key (`docs/reconciliation/controls/client_incurred_claims.md`).
* If the owners want Eclipse, PAS and party data treated as separate systems (so their joins appear in the Gate 1 `cross_system_joins` confirm list), `project.yaml` sources must declare them as separate systems and `wtw-agentic-de init` must be rerun. This is a possible Gate 1 question, not a data gap.
* No row-level values from any column were read in this session; only counts.
