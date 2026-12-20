---
term: Recoveries
synonyms: [recovered, salvage and subrogation]
domain: marine_cargo_loss_ratio
subdomain: claims_experience
related_terms: [Salvage, Subrogation, Net Loss Ratio]
sources: ['https://content.naic.org/sites/default/files/publication-app-manual.pdf', 'https://www.irmi.com/articles/expert-commentary/a-reinsurers-right-to-recoveries']
---
## Definition

Amounts recovered after a loss, mainly salvage and subrogation; anticipated recoveries net of recovery expenses are deducted from unpaid losses and received recoveries reduce paid losses ([NAIC Accounting Practices and Procedures Manual](https://content.naic.org/sites/default/files/publication-app-manual.pdf); [IRMI](https://www.irmi.com/articles/expert-commentary/a-reinsurers-right-to-recoveries)).

## Business context

Separates gross from net loss experience, one of the two choices the owner names as material.

## Data usage

Source tables: published.loss_claims_financial_detail, raw.eclipse_loss

sum(recovered_total) where is_current; raw.eclipse_loss.RecoverySalvage, RecoverySubrogation, RecoveryIndemnity, RecoveryEstimated at source (estimated vs received to confirm in EDA).
