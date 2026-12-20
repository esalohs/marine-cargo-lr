---
term: Accident Year
synonyms: [AY, loss year]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Underwriting Year]
sources: ['https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf', 'https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf']
---
## Definition

Losses assigned to the year in which the loss occurred; the accident year ratio is incurred losses for claims occurring in the year over premium earned in the year ([Lloyd's CMR Guidebook](https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf); [NAIC Auto Insurance Database](https://content.naic.org/sites/default/files/publication-aut-pb-auto-insurance-database.pdf)).

## Business context

Alternative basis to underwriting year.

## Data usage

Source tables: published.loss_claims, raw.eclipse_loss

year(loss_claims.accident_date) or year(eclipse_loss.IncidentDate).
