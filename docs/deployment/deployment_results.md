# Genie Agent Deployment Results

Session 09 (wave 5), build run 819822750933730 (run started 2026-12-21T00:50:02Z). Bundle `ontology-genie-agents`, target `dev`, deployed from branch `genie-build-development` at commit 1002e684. SDK 0.1.9.

## Agents

| resource key | space id | title | deploy time (UTC) | probe question | attachment type | query state | rows | error |
|---|---|---|---|---|---|---|---|---|
| marine_cargo_loss_ratio_agent | 01f1fcdf47231666aac1d6c9886a8b73 | [dev ethan_lee] Marine Cargo Loss Ratio Agent | 2026-12-21T01:38:52Z | What is the claim frequency per policy by underwriting year? | query | SUCCEEDED | 6 | none |

Deploy time is the space `create_time` / `update_time` from `GET /api/2.0/genie/spaces/<id>`, after the build run started. Warehouse 9b2a4bf687b0b607 (resolved target).

## Steps

1. Render: `geniespace render agents .rendered --params docs/registration/resolved_target.json --check` (in-process, on a /tmp copy): rc 0, "target schema and 4 identifiers resolve". The output is byte-identical to the existing `ontology-genie-agents/.rendered/` file (sha256 0f7ae89b924d...), no unresolved tokens, `validate_space` returned [].
2. `bundle validate --strict --target dev`: Validation OK.
3. `bundle deploy --target dev`: `Created genie_spaces.marine_cargo_loss_ratio_agent` (1 created, 0 changed, 0 deleted).
4. `bundle summary`: space id above.
5. Probe: `start_conversation_and_wait` returned COMPLETED in about 26 s with a query attachment over `mv_marine_cargo_loss_ratio_policy` (`MEASURE(\`Claim Frequency per Policy\`)` by `Underwriting Year`); `get_message_attachment_query_result` state SUCCEEDED, 6 rows (2021: 1.024, 2022: 1.000, 2023: 1.023).

Probe conversation: 01f1fcdf54441ff6bcf43c9f00ae4155, message 01f1fcdf54d4167aa1d01dae968f0ade.

## Notes for later sessions

* The agent's text answer says the frequency drops to 0.00 in the last year (2026, an underwriting year with policies but no claims yet). Not a failure; benchmark authors (session 10) may want a question that filters to developed years.
