---
term: Paid Loss Ratio
synonyms: [paid LR]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Incurred Loss Ratio, Paid Loss]
sources: ['https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf', 'https://content.naic.org/sites/default/files/inline-files/2024%20Product%20Filing%20Review%20Handbook%20Provided%20to%20SBI%207-29-25_1.pdf']
---
## Definition

Paid losses divided by earned premium; the same framework as the incurred loss ratio but excluding outstanding reserves ([Lloyd's CMR Guidebook](https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf); [NAIC Product Filing Review Handbook](https://content.naic.org/sites/default/files/inline-files/2024%20Product%20Filing%20Review%20Handbook%20Provided%20to%20SBI%207-29-25_1.pdf)).

## Business context

Shows cash experience; the gap to the incurred ratio indicates reserve weight, which is larger for slow-settling general average claims.

## Data usage

Source tables: published.loss_claims_financial_detail, raw.pas_policy

Proxy: denominator is gross written premium, not earned premium.

sum(paid_total where is_current) / sum(gross_premium) by underwriting year.

Not a pre-computed measure. In the metric views, compute it across two views: Paid Loss (USD) from mv_marine_cargo_loss_ratio_claims divided by Written Gross Premium (USD) from mv_marine_cargo_loss_ratio_policy. Aggregate each view separately by Underwriting Year, join the two results on Underwriting Year, then divide.
