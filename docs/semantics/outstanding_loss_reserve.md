---
term: Outstanding Loss Reserve
synonyms: [outstanding, case reserve, OS]
domain: marine_cargo_loss_ratio
subdomain: claims_experience
related_terms: [Incurred Loss, Paid Loss]
sources: ['https://content.naic.org/sites/default/files/inline-files/2024%20Product%20Filing%20Review%20Handbook%20Provided%20to%20SBI%207-29-25_1.pdf']
---
## Definition

The estimate of amounts still to be paid on reported claims; incurred equals paid plus outstanding ([NAIC Product Filing Review Handbook](https://content.naic.org/sites/default/files/inline-files/2024%20Product%20Filing%20Review%20Handbook%20Provided%20to%20SBI%207-29-25_1.pdf)).

## Business context

Large for open and general average claims; the outstanding share shows how mature an underwriting year is.

## Data usage

Source tables: published.loss_claims_financial_detail, raw.eclipse_loss

sum(outstanding_total) where is_current; raw.eclipse_loss.OutstandingClaim + OutStandingFees at source.
