---
term: Risk Code
synonyms: [Lloyd's risk code, class of business]
domain: marine_cargo_loss_ratio
subdomain: policy_premium
related_terms: [Lloyd's Catastrophe Code]
sources: ['https://www.lloyds.com/market-resources/underwriting/risk-codes', 'https://www.lloyds.com/market-resources/tools/crystal-plus/risk-location-guidance/class-of-business/marine']
---
## Definition

A Lloyd's code classifying the type of business written; Lloyd's listings are the sole source of correct codes ([Lloyd's Risk codes](https://www.lloyds.com/market-resources/underwriting/risk-codes)). Marine cargo covers physical damage to cargo in transit by sea and up to 60 days in storage ([Lloyd's Marine class guidance](https://www.lloyds.com/market-resources/tools/crystal-plus/risk-location-guidance/class-of-business/marine)).

## Business context

Filters marine cargo business from other classes.

## Data usage

Source tables: raw.eclipse_loss

RiskCode, ClassOfBusiness.

## Values from EDA

values_from_eda: true

Columns: raw.eclipse_loss.RiskCode, raw.eclipse_loss.ClassOfBusiness
