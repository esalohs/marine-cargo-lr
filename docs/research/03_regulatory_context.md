# 03 Regulatory Context — marine_cargo_loss_ratio

## Summary
Marine cargo sits in the Solvency II line of business "marine, aviation and transport", which is a segment for premium and reserve risk. Lloyd's market business is classified by risk code and catastrophe events by mandatory catastrophe codes. US statutory accounting (NAIC SSAP 55) sets how salvage and subrogation reduce losses. Claimant, insured and client names are personal data under the GDPR and UK GDPR when they identify a living person.

## Findings

### Solvency II
* Annex I of Delegated Regulation (EU) 2015/35 defines marine, aviation and transport insurance to include loss of or damage to goods in transit irrespective of the form of transport ([Commission Delegated Regulation (EU) 2015/35](https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX%3A32015R0035)); EIOPA's rulebook lists the classes ([Classes of Non-Life Insurance - EIOPA](https://www.eiopa.europa.eu/rulebook/solvency-ii-single-rulebook/article-2408_en)).
* The non-life premium and reserve risk sub-module has a segment "marine, aviation and transport insurance and proportional reinsurance" ([Annex II to Delegated Regulation (EU) 2015/35](https://ec.europa.eu/info/law/better-regulation/api/download/090166e5bf0e6732)).

### Lloyd's market reporting
* Lloyd's risk code listings are the sole source of correct codes for processing and reporting business ([Risk codes - Lloyd's](https://www.lloyds.com/market-resources/underwriting/risk-codes)).
* It is compulsory to report all listed catastrophe codes, even as a nil return ([Catastrophe Codes - Lloyd's](https://www.lloyds.com/market-resources/claims-for-market-participants/catastrophe-portal/catastrophe-codes)).
* Lloyd's maps risk codes to higher-level classes; marine cargo appears in the marine grouping ([Market Analysis Risk Code Mappings](https://assets.lloyds.com/media/813540a9-5d8b-4648-bc37-b742239eaa6d/Risk-code-mappings-and-descriptions.pdf)).

### Statutory accounting of recoveries and currency
* NAIC SSAP 55: estimated salvage and subrogation, net of recovery expenses, is deducted from unpaid losses; recoveries received reduce paid losses ([Accounting Practices and Procedures Manual](https://content.naic.org/sites/default/files/publication-app-manual.pdf)).
* NAIC guidance records claims at the exchange rate in effect when incurred, with later FX adjustments ([NAIC issue paper](https://content.naic.org/sites/default/files/inline-files/081_K.pdf)).

### Privacy
* GDPR Article 4(1) defines personal data as information relating to an identified or identifiable natural person, including by a name ([Regulation (EU) 2016/679](https://eur-lex.europa.eu/eli/reg/2016/679/oj/eng/)); the ICO gives the same UK GDPR definition ([What is personal data? - ICO](https://app-ico-public-prod-uksouth.azurewebsites.net/for-organisations/uk-gdpr-guidance-and-resources/personal-information-what-is-it/what-is-personal-data/what-is-personal-data/)).
* No source was found that sets a regulatory formula for a marine cargo loss ratio; loss ratio definitions here are market conventions (see 02).

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| Solvency II marine line | raw.eclipse_loss ClassOfBusiness | dimension / filter |
| Lloyd's risk code | raw.eclipse_loss RiskCode | dimension / filter |
| Lloyd's catastrophe code | raw.eclipse_loss lloydscatastrophecode, CATStartdate, CATEnddate | dimension; separate cat from attritional |
| SSAP 55 recoveries | published.loss_claims_financial_detail recovered_*; raw.eclipse_loss Recovery* | net-of-recoveries measures |
| Personal data | published.loss_claims claimant_name; raw.pas_policy insured_name, client_name; raw.client_party party_name; raw.eclipse_loss ClientName, CleansedClientName | exclude from Genie agents or mask; names of companies are not personal data, individuals are |

## Open questions
* Are any insureds or claimants individuals (personal data) or only companies?
* Which regulatory basis (Lloyd's, Solvency II, NAIC) does the owner report on, if any?

## Sources
1. [Commission Delegated Regulation (EU) 2015/35](https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX%3A32015R0035) — EUR-Lex
2. [Classes of Non-Life Insurance - EIOPA](https://www.eiopa.europa.eu/rulebook/solvency-ii-single-rulebook/article-2408_en) — EIOPA
3. [Annex II to Delegated Regulation (EU) 2015/35](https://ec.europa.eu/info/law/better-regulation/api/download/090166e5bf0e6732) — European Commission
4. [Risk codes - Lloyd's](https://www.lloyds.com/market-resources/underwriting/risk-codes) — Lloyd's
5. [Catastrophe Codes - Lloyd's](https://www.lloyds.com/market-resources/claims-for-market-participants/catastrophe-portal/catastrophe-codes) — Lloyd's
6. [Market Analysis Risk Code Mappings](https://assets.lloyds.com/media/813540a9-5d8b-4648-bc37-b742239eaa6d/Risk-code-mappings-and-descriptions.pdf) — Lloyd's
7. [Accounting Practices and Procedures Manual](https://content.naic.org/sites/default/files/publication-app-manual.pdf) — NAIC, 2026
8. [NAIC issue paper](https://content.naic.org/sites/default/files/inline-files/081_K.pdf) — NAIC
9. [Regulation (EU) 2016/679](https://eur-lex.europa.eu/eli/reg/2016/679/oj/eng/) — EUR-Lex
10. [What is personal data? - ICO](https://app-ico-public-prod-uksouth.azurewebsites.net/for-organisations/uk-gdpr-guidance-and-resources/personal-information-what-is-it/what-is-personal-data/what-is-personal-data/) — ICO
