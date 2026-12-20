---
term: Incurred Loss
synonyms: [incurred, losses incurred, total incurred]
domain: marine_cargo_loss_ratio
subdomain: claims_experience
related_terms: [Paid Loss, Outstanding Loss Reserve, Incurred Loss Ratio]
sources: ['https://content.naic.org/sites/default/files/inline-files/2024%20Product%20Filing%20Review%20Handbook%20Provided%20to%20SBI%207-29-25_1.pdf']
---
## Definition

Paid losses plus outstanding loss reserves (case reserves and IBNR) ([NAIC Product Filing Review Handbook](https://content.naic.org/sites/default/files/inline-files/2024%20Product%20Filing%20Review%20Handbook%20Provided%20to%20SBI%207-29-25_1.pdf)).

## Business context

Numerator of the incurred loss ratio; reconciled to the client incurred control by client, underwriting year and currency.

## Data usage

Source tables: published.loss_claims_financial_detail, raw.eclipse_loss

sum(incurred_total) where is_current, in currency_code (original currency); raw.eclipse_loss.TotalIncurred at source. Case reserves only; no IBNR column was found.
