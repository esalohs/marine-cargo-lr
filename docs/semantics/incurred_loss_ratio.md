---
term: Incurred Loss Ratio
synonyms: [loss ratio, LR, incurred LR]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Incurred Loss, Earned Premium, Paid Loss Ratio, Net Loss Ratio]
sources: ['https://www.irmi.com/term/insurance-definitions/incurred-loss-ratio', 'https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf']
---
## Definition

Incurred losses divided by earned premium, expressed as a percentage ([IRMI](https://www.irmi.com/term/insurance-definitions/incurred-loss-ratio); [Lloyd's CMR Guidebook](https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf)).

## Business context

The headline underwriting KPI for marine cargo, reported by underwriting year, client and conveyance. The owner's domain context requires two explicit choices: gross or net of recoveries, and final adjusted premium or deposit premium as denominator.

## Data usage

Source tables: published.loss_claims_financial_detail, published.loss_claims, published.claim_policy, raw.pas_policy, published.claims_stats_policy_summary

Proxy: denominator is gross written (policy) premium from raw.pas_policy.gross_premium, not earned premium; no earned or adjusted premium column was found in table metadata.

sum(incurred_total where is_current) / sum(gross_premium) by underwriting year = year(pas_policy.inception). claims_stats_policy_summary.loss_ratio is an existing precomputed USD version (incurred_usd / gross_premium_usd) to reconcile against.
