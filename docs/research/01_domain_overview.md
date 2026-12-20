# 01 Domain Overview and Terminology — marine_cargo_loss_ratio

## Summary
Marine cargo insurance covers goods in transit and, for a limited period, in storage. Most cargo business is written on open covers with a deposit premium that is adjusted to declared values at year end. Claims are partial losses (particular average), total losses, or contributions to general average, and they can be reduced by salvage and subrogation recoveries. The owner's domain context groups claims by conveyance, because the limit attaches per conveyance, and asks for general average to be tracked as its own population.

## Findings

### Scope of the class
* Lloyd's describes marine cargo as cover for physical damage to cargo and related liabilities while in transit by sea and for up to 60 days in storage ([Marine - Lloyd's](https://www.lloyds.com/market-resources/tools/crystal-plus/risk-location-guidance/class-of-business/marine)).
* Cargo cover is usually written on the Institute Cargo Clauses (A), (B) or (C) plus war and strikes clauses ([Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf)). ICC (A) expressly covers general average and salvage charges ([Institute Cargo Clauses (A)](https://assets.lloyds.com/media/45d4756f-2f79-4b6c-9522-13a90e6593ba/ICC%20A%201982%20%282%29.pdf)).

### Contract structure
* **Open cover / open policy**: covers repeated shipments, normally for 12 months at agreed rates subject to declarations ([Marine Cargo Insurance | Howden Belgium](https://www.howdengroup.com/be-en/cover/marine-cargo); [Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf)).
* **Declarations**: each transit, or periodic turnover, is declared to the insurer for premium accounting ([Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf)).
* **Deposit and adjustment premium**: a deposit premium is paid at inception from estimated turnover; at year end the full premium on actual declarations is compared with the deposit and an additional or return premium is due, subject to a minimum premium ([Marine Cargo Policy Wording (Marsh)](https://www.au.marsh.com/content/dam/marsh-affinity-2/pacific/documents/jobs-australia/Marine-Cargo-Policy-Wording.pdf)).
* **Conveyance and per-conveyance limit**: the conveyance is the vessel, aircraft or land transport carrying the goods; open covers often carry a per-conveyance (per-bottom) limit rather than a fixed sum insured ([Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf)).

### Claims
* **Particular average** is a partial loss borne by the cargo interest ([Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf)).
* **General average (GA)** is a voluntary, reasonable sacrifice or expenditure to save the common adventure, shared by ship and cargo; cargo interests give a GA bond plus a cash deposit or insurer's GA guarantee before release ([CMI Guidelines relating to General Average](https://iumi.com/document/view/CMI_GA_Guidelines_and_Security_Forms__6422a6b569b3d.pdf)). The current version of the governing rules is York-Antwerp Rules 2016, with the Rule XXI amendment of October 2022 ([York-Antwerp Rules (YAR) - CMI](https://comitemaritime.org/work/york-antwerp-rules-yar/)). GA calculations can take a number of years ([Demystifying General Average (TT Club)](https://www.ttclub.com/fileadmin/uploads/tt-club/Migrated/media/files/tt-club/stop-loss/ttc-sl24-demystifying-general-average.pdf)).
* **Salvage** is value recoverable after a loss and **subrogation** is the insurer's right to recover from a liable third party ([Glossary of Insurance Terms (NAIC)](https://content.naic.org/glossary-insurance-terms); [A Reinsurer's Right to Recoveries (IRMI)](https://www.irmi.com/articles/expert-commentary/a-reinsurers-right-to-recoveries)).
* **Incurred = paid + outstanding** (case reserves and IBNR) ([Product Filing Review Handbook (NAIC)](https://content.naic.org/sites/default/files/inline-files/2024%20Product%20Filing%20Review%20Handbook%20Provided%20to%20SBI%207-29-25_1.pdf)).

### Core entities
Policy (open cover) and client; premium (deposit, adjusted, written, earned); claim and claim movement (paid, outstanding, incurred, recoveries); conveyance (vessel/voyage or storage location); currency and FX rate; underwriting year and accident year.

### Owner domain context (not web-sourced)
`sdk_config.json` states: loss ratio is incurred loss over earned premium; claims are grouped by conveyance rather than occurrence; one limit is subscribed horizontally, so no layer allocation; the two material choices are gross vs net of recoveries and final adjusted vs deposit premium; development is short except general average, which is tracked separately.

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| Incurred = paid + outstanding | published.loss_claims_financial_detail incurred_total, paid_total, outstanding_total; raw.eclipse_loss TotalIncurred, PaidIndemnity, PaidFees, OutstandingClaim, OutStandingFees | measures |
| Recoveries (salvage, subrogation) | published.loss_claims_financial_detail recovered_*; raw.eclipse_loss RecoverySalvage, RecoverySubrogation, RecoveryIndemnity, RecoveryEstimated | net-of-recoveries measures |
| General average population | raw.eclipse_loss ClaimType; published.loss_claims coverage_type, claim_scope_code | filter (codes confirmed in EDA) |
| Conveyance grouping | raw.eclipse_loss LocationName, DetailedLossLocation; published.claims_stats_claim_lines location, interest | dimension (mapping confirmed in EDA) |
| Open cover premium | raw.pas_policy gross_premium, inception, expiration, currency_code | denominator, underwriting year |
| Multi-currency | raw.fx_rates rate_to_usd, rate_type, effective_date | USD conversion |
| Client | raw.client_party; published.loss_claims client_party_id | dimension, reconciliation key |

## Open questions
* Which column identifies a conveyance (vessel/voyage) versus a storage location?
* Is there any record of deposit versus adjusted premium, or only a single gross premium per policy?
* Which claim type code marks general average?
* What does hereto_share_pct represent (the broker's or insurer's signed share)? No public definition was found.

## Sources
1. [Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf) — IUMI, 2025
2. [Institute Cargo Clauses (A)](https://assets.lloyds.com/media/45d4756f-2f79-4b6c-9522-13a90e6593ba/ICC%20A%201982%20%282%29.pdf) — Lloyd's
3. [Marine - Lloyd's](https://www.lloyds.com/market-resources/tools/crystal-plus/risk-location-guidance/class-of-business/marine) — Lloyd's
4. [Marine Cargo Insurance | Howden Belgium](https://www.howdengroup.com/be-en/cover/marine-cargo) — Howden
5. [Marine Cargo Policy Wording (Marsh)](https://www.au.marsh.com/content/dam/marsh-affinity-2/pacific/documents/jobs-australia/Marine-Cargo-Policy-Wording.pdf) — Marsh
6. [CMI Guidelines relating to General Average](https://iumi.com/document/view/CMI_GA_Guidelines_and_Security_Forms__6422a6b569b3d.pdf) — CMI / IUMI
7. [York-Antwerp Rules (YAR) - CMI](https://comitemaritime.org/work/york-antwerp-rules-yar/) — CMI (YAR 2016, amended 2022)
8. [Demystifying General Average (TT Club)](https://www.ttclub.com/fileadmin/uploads/tt-club/Migrated/media/files/tt-club/stop-loss/ttc-sl24-demystifying-general-average.pdf) — TT Club
9. [Glossary of Insurance Terms (NAIC)](https://content.naic.org/glossary-insurance-terms) — NAIC
10. [A Reinsurer's Right to Recoveries (IRMI)](https://www.irmi.com/articles/expert-commentary/a-reinsurers-right-to-recoveries) — IRMI
11. [Product Filing Review Handbook (NAIC)](https://content.naic.org/sites/default/files/inline-files/2024%20Product%20Filing%20Review%20Handbook%20Provided%20to%20SBI%207-29-25_1.pdf) — NAIC, 2024
