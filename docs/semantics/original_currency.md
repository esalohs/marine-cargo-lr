---
term: Original Currency
synonyms: [native currency, settlement currency, USD conversion]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Incurred Loss Ratio]
sources: ['https://content.naic.org/sites/default/files/inline-files/081_K.pdf', 'https://assets.lloyds.com/assets/pdf-syndicate-reports-and-accounts-2014-6111-u/1/2014_6111_u.pdf']
---
## Definition

The currency in which a policy or claim is transacted. NAIC guidance records claims in reporting currency at the rate in effect when the claim is incurred ([NAIC issue paper](https://content.naic.org/sites/default/files/inline-files/081_K.pdf)); Lloyd's translates at average rates as a proxy for transaction rates ([Lloyd's syndicate accounts](https://assets.lloyds.com/assets/pdf-syndicate-reports-and-accounts-2014-6111-u/1/2014_6111_u.pdf)).

## Business context

Loss ratios are reported in original currency and in USD; the control is in native currency.

## Data usage

Source tables: raw.fx_rates, raw.pas_policy, published.loss_claims_financial_detail, published.claims_stats_policy_summary

currency_code; USD = amount * fx_rates.rate_to_usd for the chosen rate_type and effective_date (summary table records fx_rate_type).

## Values from EDA

values_from_eda: true

Columns: raw.fx_rates.rate_type, published.claims_stats_policy_summary.fx_rate_type
