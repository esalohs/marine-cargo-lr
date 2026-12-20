---
term: Claim Severity
synonyms: [average claim cost]
domain: marine_cargo_loss_ratio
subdomain: claims_experience
related_terms: [Claim Frequency, Incurred Loss]
sources: ['https://www.irmi.com/articles/expert-commentary/measuring-exposure-in-business-insurance']
---
## Definition

Total loss amount divided by claim count ([IRMI, Measuring Exposure](https://www.irmi.com/articles/expert-commentary/measuring-exposure-in-business-insurance)).

## Business context

Average cost per claim; general average claims should be shown separately.

## Data usage

Source tables: published.loss_claims_financial_detail, published.loss_claims

sum(incurred_total) / count(distinct claim_id), is_current rows.
