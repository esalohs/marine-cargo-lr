---
term: Conveyance
synonyms: [vessel, voyage, conveyance group]
domain: marine_cargo_loss_ratio
subdomain: claims_experience
related_terms: [Per-Conveyance Limit]
sources: ['https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf']
---
## Definition

The transport vehicle or mode carrying the cargo, such as a vessel, aircraft or land transport ([IUMI Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf)).

## Business context

The owner's domain context groups claims by conveyance (vessel and voyage, or location for storage) rather than by occurrence, because the limit attaches per conveyance.

## Data usage

Source tables: raw.eclipse_loss, published.claims_stats_claim_lines

group by vessel or voyage, else storage location: candidates LocationName, DetailedLossLocation, interest, location; not yet mapped until EDA.
