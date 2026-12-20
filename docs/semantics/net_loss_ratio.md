---
term: Net Loss Ratio
synonyms: [loss ratio net of recoveries]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Incurred Loss Ratio, Recoveries, Gross Loss Ratio]
sources: ['https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf', 'https://content.naic.org/sites/default/files/publication-app-manual.pdf']
---
## Definition

In standard usage, losses net of reinsurance recoveries divided by net earned premium ([Lloyd's CMR Guidebook](https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf)). In this domain the owner defines net as net of claim recoveries (salvage, subrogation), which NAIC SSAP 55 deducts from losses ([NAIC Accounting Practices and Procedures Manual](https://content.naic.org/sites/default/files/publication-app-manual.pdf)).

## Business context

The owner's domain context names gross versus net of recoveries as one of the two decisions that move the answer; both must be reported side by side.

## Data usage

Source tables: published.loss_claims_financial_detail, raw.eclipse_loss, raw.pas_policy

Proxy: net of salvage and subrogation recoveries, not net of reinsurance; denominator is gross written premium, not net earned premium.

(sum(incurred_total) - sum(recovered_total)) / sum(gross_premium), is_current rows only; confirm in EDA whether incurred_total is already net of recovered_total.
