---
term: Paid Loss
synonyms: [paid, paid claims]
domain: marine_cargo_loss_ratio
subdomain: claims_experience
related_terms: [Incurred Loss, Paid Loss Ratio]
sources: ['https://content.naic.org/sites/default/files/publication-app-manual.pdf']
---
## Definition

Claim amounts actually paid; recoveries received are reported as reductions of paid losses under NAIC SSAP 55 ([NAIC Accounting Practices and Procedures Manual](https://content.naic.org/sites/default/files/publication-app-manual.pdf)).

## Business context

Paid component of incurred loss; drives the paid loss ratio.

## Data usage

Source tables: published.loss_claims_financial_detail, raw.eclipse_loss

sum(paid_total) where is_current (paid_claim + paid_expense + paid_medical); raw.eclipse_loss.PaidIndemnity + PaidFees at source.
