---
term: Claim Status
synonyms: [status]
domain: marine_cargo_loss_ratio
subdomain: claims_experience
related_terms: [Outstanding Loss Reserve]
sources: ['https://content.naic.org/sites/default/files/inline-files/2024%20Product%20Filing%20Review%20Handbook%20Provided%20to%20SBI%207-29-25_1.pdf']
---
## Definition

Whether a claim is open, closed or reopened; open claims carry outstanding reserves that make immature years unreliable ([NAIC Product Filing Review Handbook](https://content.naic.org/sites/default/files/inline-files/2024%20Product%20Filing%20Review%20Handbook%20Provided%20to%20SBI%207-29-25_1.pdf)).

## Business context

Filters mature versus open claim populations.

## Data usage

Source tables: raw.eclipse_loss, published.loss_claims, published.claims_stats_claim_lines

ClaimStatus, claim_status_code, claim_status.

## Values from EDA

values_from_eda: true

Columns: raw.eclipse_loss.ClaimStatus, published.loss_claims.claim_status_code, published.claims_stats_claim_lines.claim_status
