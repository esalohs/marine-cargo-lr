---
term: Lloyd's Catastrophe Code
synonyms: [cat code, major loss code]
domain: marine_cargo_loss_ratio
subdomain: claims_experience
related_terms: [Risk Code]
sources: ['https://www.lloyds.com/market-resources/claims-for-market-participants/catastrophe-portal/catastrophe-codes']
---
## Definition

A Lloyd's code identifying a catastrophe or major loss event; reporting all listed codes is compulsory, even as a nil return ([Lloyd's Catastrophe Codes](https://www.lloyds.com/market-resources/claims-for-market-participants/catastrophe-portal/catastrophe-codes)).

## Business context

Lets cat events be separated from attritional cargo losses.

## Data usage

Source tables: raw.eclipse_loss

lloydscatastrophecode, CATStartdate, CATEnddate.

## Values from EDA

values_from_eda: true

Columns: raw.eclipse_loss.lloydscatastrophecode
