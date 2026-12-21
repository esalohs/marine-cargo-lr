---
term: Outstanding Reserves to Premium Ratio
synonyms: [outstanding to premium, reserves as a percentage of premium, outstanding reserves ratio]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Outstanding Loss Reserve, Gross Written Premium, Incurred Loss Ratio, Paid Loss Ratio]
sources: ['https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf']
---
## Definition

Outstanding case reserves divided by premium for the same underwriting year: the part of the incurred loss ratio that is not yet paid ([Lloyd's CMR Guidebook](https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf)).

## Business context

Shows how much of each year's loss ratio still depends on reserves. It is higher for recent years and for slow-settling general average claims.

## Data usage

Source tables: published.loss_claims_financial_detail, raw.pas_policy

Proxy: denominator is gross written premium, not earned premium.

Not a pre-computed measure. In the metric views, compute it across two views: Outstanding Loss Reserve (USD) from mv_marine_cargo_loss_ratio_claims divided by Written Gross Premium (USD) from mv_marine_cargo_loss_ratio_policy. Aggregate each view separately by Underwriting Year, join the two results on Underwriting Year, then divide.
