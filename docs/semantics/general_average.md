---
term: General Average
synonyms: [GA, general average contribution]
domain: marine_cargo_loss_ratio
subdomain: claims_experience
related_terms: [Particular Average, Claim Type]
sources: ['https://iumi.com/document/view/CMI_GA_Guidelines_and_Security_Forms__6422a6b569b3d.pdf', 'https://comitemaritime.org/work/york-antwerp-rules-yar/', 'https://www.ttclub.com/fileadmin/uploads/tt-club/Migrated/media/files/tt-club/stop-loss/ttc-sl24-demystifying-general-average.pdf']
---
## Definition

A voluntary and reasonable sacrifice or expenditure made to preserve the whole maritime adventure from a common peril, shared by ship and cargo interests under the York-Antwerp Rules ([CMI GA Guidelines](https://iumi.com/document/view/CMI_GA_Guidelines_and_Security_Forms__6422a6b569b3d.pdf)). The current CMI-recommended version is York-Antwerp Rules 2016, with the 2022 amendment to Rule XXI ([CMI York-Antwerp Rules](https://comitemaritime.org/work/york-antwerp-rules-yar/)).

## Business context

GA adjustments can take a number of years ([TT Club, Demystifying General Average](https://www.ttclub.com/fileadmin/uploads/tt-club/Migrated/media/files/tt-club/stop-loss/ttc-sl24-demystifying-general-average.pdf)), so the owner requires GA claims to be tracked as a separate population and kept out of mature-year comparisons.

## Data usage

Source tables: raw.eclipse_loss, published.loss_claims

flag claims as GA from a coded claim type column; not yet mapped until EDA confirms the code.

## Values from EDA

values_from_eda: true

Columns: raw.eclipse_loss.ClaimType, published.loss_claims.coverage_type, published.loss_claims.claim_scope_code
