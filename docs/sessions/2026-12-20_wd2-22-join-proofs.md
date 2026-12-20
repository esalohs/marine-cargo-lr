# Session 22 (wave d2): Cross-system join proofs

Run 139442061082799, mode edit (allow_execute), branch genie-build-development (checked from `.git/HEAD`). First run (continuation 0, no earlier status file). SDK 0.1.9 installed from the release wheel (`__version__` 0.1.9); plain `%pip install` failed against the serverless constraints, so it was installed with `pip install --no-deps` (jsonschema already present).

## Problem and finding

`docs/plans/de_sources.json` declares one source system, "Claims and policy sources". All 7 included tables in `docs/scope/proposed_scope.md` are in it, so there are no joins between included tables of different systems. The SDK rule (`joins.rule_problems`) makes any join between same-system tables `within_system`, which is session 04's scope.

## Changes

* `docs/joins/join_proofs.md` (new): states the zero-join result with an empty join table, lists the 7 included tables with verified primary keys and row counts and the query, and notes for session 23.
* `docs/joins/joins.json` (new): 7 tables (system, layer `source`, role, grain, primary key, exact row count), `joins: []`, `produced_by.session` "22".

## Decisions

* Did not measure joins between Eclipse, PAS, party and FX tables: they are within the declared system (session 04). Doing it here would duplicate session 04 and break the `scope` rule.
* Possible Gate 1 question: if owners want those origins as separate systems, `project.yaml` must declare them and `init` be rerun.

## Checks

| Check | Result |
|---|---|
| Primary keys unique and non-null on full tables (7 tables, exact `count(DISTINCT)`) | pass: distinct = rows, 0 null keys for all 7 |
| `joins.load("docs/joins/joins.json")` | pass (0 joins, 7 tables) |
| join_proofs.md and joins.json have the same joins (none) and same tables/row counts | pass (checked in Python) |
| No row-level values from sensitive columns | pass (counts only) |

Row counts: client_party 48, fx_rates 30,312, pas_policy 219, stg__eclipse_loss 4,471, claim_policy 219, loss_claims 223, loss_claims_financial_detail 447 (same as session 20).

## Requests

None. Session 04 should use system name "Claims and policy sources" and the same primary keys and row counts so the two joins.json files agree.
