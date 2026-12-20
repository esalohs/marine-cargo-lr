---
term: Underwriting Year
synonyms: [UW year, year of account, UWY]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Accident Year, Incurred Loss Ratio]
sources: ['https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf']
---
## Definition

The year to which premium and losses are attributed by the year the business was written ([Lloyd's CMR Guidebook](https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf)).

## Business context

Primary reporting period for marine cargo loss ratios; IUMI publishes cargo loss ratios by underwriting year.

## Data usage

Source tables: raw.pas_policy, published.claim_policy

year(raw.pas_policy.inception) or year(claim_policy.policy_effective_date).
