---
term: Gross Loss Ratio
synonyms: [gross LR]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Net Loss Ratio, Incurred Loss Ratio]
sources: ['https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf', 'https://iumi.com/wp-content/uploads/2024/12/Global-Marine-Insurance-Report-2023.pdf']
---
## Definition

Losses before recoveries divided by gross premium ([Lloyd's CMR Guidebook](https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf)). IUMI publishes cargo loss ratios on a gross premium, paid plus outstanding claims basis ([IUMI Global Marine Insurance Report 2023](https://iumi.com/wp-content/uploads/2024/12/Global-Marine-Insurance-Report-2023.pdf)).

## Business context

The basis comparable with IUMI market benchmarks.

## Data usage

Source tables: published.loss_claims_financial_detail, raw.pas_policy

Proxy: denominator is gross written premium, not earned premium.

sum(incurred_total, before deducting recovered_total) / sum(gross_premium).
