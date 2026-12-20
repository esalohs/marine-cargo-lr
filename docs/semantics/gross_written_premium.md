---
term: Gross Written Premium
synonyms: [GWP, gross premium]
domain: marine_cargo_loss_ratio
subdomain: policy_premium
related_terms: [Earned Premium, Incurred Loss Ratio]
sources: ['https://content.naic.org/sites/default/files/inline-files/2024%20Product%20Filing%20Review%20Handbook%20Provided%20to%20SBI%207-29-25_1.pdf']
---
## Definition

Premium written when the policy is bound, regardless of how much is earned ([NAIC Product Filing Review Handbook](https://content.naic.org/sites/default/files/inline-files/2024%20Product%20Filing%20Review%20Handbook%20Provided%20to%20SBI%207-29-25_1.pdf)).

## Business context

The premium figure available in the policy source and the proxy denominator for loss ratios.

## Data usage

Source tables: raw.pas_policy, published.claims_stats_policy_summary

sum(pas_policy.gross_premium) in currency_code; gross_premium_usd in the summary table.
