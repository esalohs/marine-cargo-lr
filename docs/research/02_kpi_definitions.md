# 02 KPI Definitions — marine_cargo_loss_ratio

## Summary
The central KPI is the incurred loss ratio: incurred losses over earned premium ([incurred loss ratio (IRMI)](https://www.irmi.com/term/insurance-definitions/incurred-loss-ratio)). Variants change the numerator (paid only, gross or net of recoveries) or the basis (underwriting year vs accident year). The sources have written gross premium but no earned or adjusted premium, so every premium-based ratio is a proxy until the data shows otherwise. General average claims are reported as a separate population.

## Findings

### KPI table
| kpi | formula | numerator | denominator | grain | time_period | source | candidate_tables | proxy |
|---|---|---|---|---|---|---|---|---|
| Incurred Loss Ratio | incurred losses / earned premium | sum(incurred_total), current valuation | earned premium | underwriting year x client x conveyance x currency | underwriting year, as at valuation date | [IRMI](https://www.irmi.com/term/insurance-definitions/incurred-loss-ratio); [Lloyd's CMR Guidebook](https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf) | published.loss_claims_financial_detail, published.loss_claims, published.claim_policy, raw.pas_policy | yes: gross written premium as denominator, not earned or adjusted premium |
| Paid Loss Ratio | paid losses / earned premium | sum(paid_total) | earned premium | same | same | [Lloyd's CMR Guidebook](https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf); [NAIC Product Filing Review Handbook](https://content.naic.org/sites/default/files/inline-files/2024%20Product%20Filing%20Review%20Handbook%20Provided%20to%20SBI%207-29-25_1.pdf) | published.loss_claims_financial_detail, raw.pas_policy | yes: gross written premium as denominator |
| Gross Loss Ratio | losses before recoveries / gross premium | sum(incurred_total) before recoveries | gross premium | same | same | [Lloyd's CMR Guidebook](https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf); [IUMI Global Marine Insurance Report 2023](https://iumi.com/wp-content/uploads/2024/12/Global-Marine-Insurance-Report-2023.pdf) | published.loss_claims_financial_detail, raw.pas_policy | yes: written, not earned, gross premium |
| Net Loss Ratio (of recoveries) | (losses - recoveries) / premium | sum(incurred_total) - sum(recovered_total) | earned premium | same | same | [Lloyd's CMR Guidebook](https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf); [NAIC SSAP 55, Accounting Practices and Procedures Manual](https://content.naic.org/sites/default/files/publication-app-manual.pdf) | published.loss_claims_financial_detail, raw.eclipse_loss, raw.pas_policy | yes: net of salvage and subrogation recoveries, not of reinsurance; written premium denominator |
| Incurred Loss | paid + outstanding reserves | sum(paid_total) + sum(outstanding_total) | n/a | claim x valuation date | as at valuation date | [NAIC Product Filing Review Handbook](https://content.naic.org/sites/default/files/inline-files/2024%20Product%20Filing%20Review%20Handbook%20Provided%20to%20SBI%207-29-25_1.pdf) | published.loss_claims_financial_detail, raw.eclipse_loss | yes: case reserves only, no IBNR column |
| Recoveries | salvage + subrogation recoveries (net of recovery expense) | sum(recovered_total) | n/a | claim | as at valuation date | [NAIC SSAP 55](https://content.naic.org/sites/default/files/publication-app-manual.pdf) | published.loss_claims_financial_detail, raw.eclipse_loss | no |
| Earned Premium | premium for coverage already provided | n/a | n/a | policy | period | [NAIC Auto Insurance Database](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf) | raw.pas_policy | yes: full gross_premium treated as earned for expired policies |
| Adjusted vs Deposit Premium | full premium on declarations - deposit premium | declared-value premium | n/a | policy year | policy year | [Marsh Marine Cargo Policy Wording](https://www.au.marsh.com/content/dam/marsh-affinity-2/pacific/documents/jobs-australia/Marine-Cargo-Policy-Wording.pdf) | none | not computable |
| Claim Frequency | claim count / exposure units | count(distinct claim_id) | exposure units | policy x underwriting year | underwriting year | [IRMI, Measuring Exposure](https://www.irmi.com/articles/expert-commentary/measuring-exposure-in-business-insurance) | published.loss_claims, raw.pas_policy | yes: claims per policy, not per exposure unit |
| Claim Severity | total loss / claim count | sum(incurred_total) | count(distinct claim_id) | client x underwriting year | underwriting year | [IRMI, Measuring Exposure](https://www.irmi.com/articles/expert-commentary/measuring-exposure-in-business-insurance) | published.loss_claims_financial_detail, published.loss_claims | no |
| General Average Incurred | incurred on GA claims, reported separately | sum(incurred_total) where GA | n/a | claim | as at valuation date | [CMI GA Guidelines](https://iumi.com/document/view/CMI_GA_Guidelines_and_Security_Forms__6422a6b569b3d.pdf); [TT Club](https://www.ttclub.com/fileadmin/uploads/tt-club/Migrated/media/files/tt-club/stop-loss/ttc-sl24-demystifying-general-average.pdf) | raw.eclipse_loss, published.loss_claims | no (GA flag from EDA) |
| Accident Year Loss Ratio | incurred on claims occurring in year / premium earned in year | sum(incurred_total) by year(accident_date) | earned premium in year | accident year | accident year | [Lloyd's CMR Guidebook](https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf) | published.loss_claims, published.loss_claims_financial_detail, raw.pas_policy | yes: no earned premium by calendar period |

### Basis rules
* Underwriting year attributes losses and premium to the year business was written; accident year to the year the loss occurred ([Lloyd's CMR Guidebook](https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf)). The request is by underwriting year.
* Under NAIC SSAP 55, anticipated recoveries are deducted from unpaid losses and received recoveries from paid losses ([Accounting Practices and Procedures Manual](https://content.naic.org/sites/default/files/publication-app-manual.pdf)), so check whether source incurred is already net.
* Currency: NAIC guidance records claims in reporting currency at the rate in effect when the claim is incurred ([NAIC issue paper](https://content.naic.org/sites/default/files/inline-files/081_K.pdf)); Lloyd's uses average rates as a proxy for transaction rates ([Lloyd's syndicate accounts](https://assets.lloyds.com/assets/pdf-syndicate-reports-and-accounts-2014-6111-u/1/2014_6111_u.pdf)). Ratios in original currency and USD must use the same rate for numerator and denominator.
* Grain: per the owner's domain context, claims aggregate by conveyance (vessel/voyage, or location for storage), not occurrence.

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| Incurred, paid, outstanding, recovered | published.loss_claims_financial_detail *_total, is_current, valued_as_of, currency_code | measures; filter is_current |
| Premium | raw.pas_policy gross_premium, currency_code | denominator |
| Precomputed ratio | published.claims_stats_policy_summary loss_ratio, incurred_usd, gross_premium_usd, fx_rate_type | cross-check |
| Underwriting year | raw.pas_policy inception | dimension |
| Accident year | published.loss_claims accident_date | dimension |
| FX | raw.fx_rates rate_to_usd, rate_type | USD conversion |

## Open questions
* Is incurred_total gross or net of recovered_total?
* Is any premium column earned or adjusted, or only written?
* Which rate_type is the reporting convention for USD?

## Sources
1. [incurred loss ratio (IRMI)](https://www.irmi.com/term/insurance-definitions/incurred-loss-ratio) — IRMI
2. [Lloyd's CMR Guidebook](https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf) — Lloyd's
3. [NAIC Product Filing Review Handbook](https://content.naic.org/sites/default/files/inline-files/2024%20Product%20Filing%20Review%20Handbook%20Provided%20to%20SBI%207-29-25_1.pdf) — NAIC, 2024
4. [NAIC Auto Insurance Database, Terms and Calculations](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf) — NAIC
5. [Accounting Practices and Procedures Manual (SSAP 55)](https://content.naic.org/sites/default/files/publication-app-manual.pdf) — NAIC, 2026
6. [IRMI, Measuring Exposure in Business Insurance](https://www.irmi.com/articles/expert-commentary/measuring-exposure-in-business-insurance) — IRMI
7. [Marsh Marine Cargo Policy Wording](https://www.au.marsh.com/content/dam/marsh-affinity-2/pacific/documents/jobs-australia/Marine-Cargo-Policy-Wording.pdf) — Marsh
8. [IUMI Global Marine Insurance Report 2023](https://iumi.com/wp-content/uploads/2024/12/Global-Marine-Insurance-Report-2023.pdf) — IUMI
9. [NAIC issue paper (foreign currency)](https://content.naic.org/sites/default/files/inline-files/081_K.pdf) — NAIC
10. [Lloyd's syndicate reports and accounts](https://assets.lloyds.com/assets/pdf-syndicate-reports-and-accounts-2014-6111-u/1/2014_6111_u.pdf) — Lloyd's
