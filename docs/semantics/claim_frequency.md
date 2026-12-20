---
term: Claim Frequency
synonyms: [claims per policy]
domain: marine_cargo_loss_ratio
subdomain: claims_experience
related_terms: [Claim Severity]
sources: ['https://www.irmi.com/articles/expert-commentary/measuring-exposure-in-business-insurance']
---
## Definition

Claim count divided by exposure units ([IRMI, Measuring Exposure](https://www.irmi.com/articles/expert-commentary/measuring-exposure-in-business-insurance)).

## Business context

Separates many-small from few-large loss experience per client and conveyance.

## Data usage

Source tables: published.loss_claims, raw.pas_policy, published.claims_stats_policy_summary

Proxy: claims per policy (claims_count per policy_number), not per exposure unit such as declared shipment value.

count(distinct claim_id) / count(distinct policy_number).
