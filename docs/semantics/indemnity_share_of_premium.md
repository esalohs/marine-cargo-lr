---
term: Indemnity Share of Premium
synonyms: [indemnity paid as a share of premium, paid indemnity to premium]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Paid Loss Ratio, Gross Written Premium, Paid Loss]
sources: ['https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf']
---
## Definition

Paid indemnity (claim payments to the insured, excluding adjuster and surveyor fees) divided by premium for the same underwriting year; the indemnity-only part of the paid loss ratio ([Lloyd's CMR Guidebook](https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf)).

## Business context

Separates what was paid to insureds from claims-handling fees when comparing paid experience with premium.

## Data usage

Source tables: published.claim_interest_financials, raw.pas_policy

Proxy: denominator is gross written premium, not earned premium.

Not a pre-computed measure. In the metric views, compute it across two views: Paid Indemnity (USD) from mv_marine_cargo_loss_ratio_claim_interest divided by Written Gross Premium (USD) from mv_marine_cargo_loss_ratio_policy. Aggregate each view separately by Underwriting Year, join the two results on Underwriting Year, then divide.
