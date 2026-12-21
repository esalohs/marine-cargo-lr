# Session 09 (wave 5): Genie Agent Deployment & Probe

Run 819822750933730, 2026-12-21. Mode edit, allow_execute, allow_deploy. SDK wheel 0.1.9 installed from `/Volumes/crb_we_wtw_agentic_de_dev/ontology_sdk/sdk_wheels/releases/0.1.9/` (`__version__` 0.1.9). Git folder on `genie-build-development` at 1002e684, clean (checked read-only). No Git commands, no agent file edits.

## Work
* Render with `--check` (in-process on a /tmp copy, the same method session 08 used because the subprocess form fails with `default auth: runtime`): rc 0, schema and 4 identifiers resolve. The result is byte-identical to the existing `.rendered/` copy, so `.rendered/` was not rewritten.
* `bundle validate --strict --target dev` in `ontology-genie-agents/`: OK.
* `bundle deploy --target dev` (approved: `bundle.deploy` of `ontology-genie-agents` dev): created `genie_spaces.marine_cargo_loss_ratio_agent`, space id `01f1fcdf47231666aac1d6c9886a8b73`, created 2026-12-21T01:38:52Z (after run start 00:50:02Z).
* Probe with the first sample question ("What is the claim frequency per policy by underwriting year?"): query attachment, SUCCEEDED, 6 rows.

## Files and assets
* `docs/deployment/deployment_results.md` (new).
* Asset: Genie space 01f1fcdf47231666aac1d6c9886a8b73 via bundle `ontology-genie-agents` (dev).

## Checks
* render --check: pass. validate_space: pass ([]). bundle validate --strict: pass. bundle deploy: pass. agent_probe: pass.

## Notes / requests
* None blocking. For session 10: the agent reports a 0.00 claim frequency for underwriting year 2026 (policies but no claims yet); consider benchmark questions that scope to developed years.
* The variable-overrides file was read only by the CLI; not printed or edited.
