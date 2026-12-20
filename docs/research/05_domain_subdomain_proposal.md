# 05 Domain / Subdomain Proposal — marine_cargo_loss_ratio

## Proposed domain
* Name: marine_cargo_loss_ratio
* Description: Marine cargo loss ratios by underwriting year, client and conveyance, gross and net of recoveries, in original currency and USD, with general average tracked separately.

Tables are named `<schema>.<table>` in the source catalog listed in `docs/inputs_report.md` (catalog omitted to keep this file workspace-neutral). The semantic layer will sit on the published tables the pipeline builds (wave d3 design); this proposal maps the current source tables.

## Subdomains
| subdomain | description | source tables | candidate metric views | glossary terms |
|---|---|---|---|---|
| loss_ratio | Loss ratios combining claims and premium by underwriting year, client, conveyance and currency | published.claims_stats_policy_summary, raw.fx_rates (shared), raw.client_party (shared) | mv_marine_cargo_loss_ratio, mv_marine_cargo_loss_ratio_usd | Incurred Loss Ratio, Paid Loss Ratio, Gross Loss Ratio, Net Loss Ratio, Underwriting Year, Accident Year, Original Currency |
| claims_experience | Claim amounts (paid, outstanding, incurred, recoveries), claim status, general average population and conveyance grouping | raw.eclipse_loss, transform.stg__eclipse_loss, transform.int__eclipse_claims_rebuilt, transform.int__eclipse_participations_rebuilt, published.loss_claims, published.loss_claims_financial_detail, published.claims_stats_claim_lines, raw.fx_rates (shared), raw.client_party (shared) | mv_marine_cargo_claims, mv_marine_cargo_general_average | Incurred Loss, Paid Loss, Outstanding Loss Reserve, Recoveries, Salvage, Subrogation, General Average, Particular Average, Conveyance, Claim Frequency, Claim Severity, Claim Status, Lloyd's Catastrophe Code |
| policy_premium | Policies (open covers), premium and policy-to-claim links | raw.pas_policy, published.claim_policy, raw.fx_rates (shared) | mv_marine_cargo_premium | Gross Written Premium, Earned Premium, Deposit Premium, Adjustment Premium, Open Cover, Declaration, Per-Conveyance Limit, Institute Cargo Clauses, Risk Code |
| data_quality | Pipeline test, contract-check and report-parse results; operational, not business KPIs (likely excluded in scope) | published.contract_check_results, published.report_parse_results, published.test_results | none | none |

## Shared dimensions
| table | used by subdomains | home subdomain (tie-break) |
|---|---|---|
| raw.fx_rates | loss_ratio, claims_experience, policy_premium | loss_ratio (every USD loss ratio KPI in 02 needs it for both numerator and denominator) |
| raw.client_party | loss_ratio, claims_experience | loss_ratio (all loss ratio KPIs are by client; listed first on a tie) |

## Rationale
The loss ratio needs both claims and premium ([02 KPI definitions](02_kpi_definitions.md)), so it is its own subdomain, while claim measures (including the separate general average population the owner asks for) and premium measures each stand alone. This follows the standard split of losses and premium in loss ratio definitions ([incurred loss ratio (IRMI)](https://www.irmi.com/term/insurance-definitions/incurred-loss-ratio)) and of open-cover premium mechanics ([Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf)). About 5 candidate metric views in total, well under max_metric_views_per_agent (30), so a single Genie agent is expected (PROJECT_MEMORY decision 1).

## Alternatives considered
* One subdomain for everything: simpler, but loses the premium/claims split that page navigation and glossary grouping use.
* A separate general_average subdomain: GA is a claim population with the same measures, so a filter or separate metric view inside claims_experience is enough.

## Owner decisions needed
* [ ] Create the domain and subdomains in UC (opt-in)
* [ ] Confirm data_quality tables are excluded from the semantic layer

## Sources
1. [incurred loss ratio (IRMI)](https://www.irmi.com/term/insurance-definitions/incurred-loss-ratio) — IRMI
2. [Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf) — IUMI, 2025
3. [CMI Guidelines relating to General Average](https://iumi.com/document/view/CMI_GA_Guidelines_and_Security_Forms__6422a6b569b3d.pdf) — CMI / IUMI
