# 04 Industry Benchmarks — marine_cargo_loss_ratio

## Summary
IUMI is the main public source of marine cargo loss ratios. Its European cargo ratios, on a gross premium, paid plus outstanding basis by underwriting year, ran from about 44% to 82% for underwriting years 2015-2022, and IUMI reported recent European and US cargo ratios near 40%. No public benchmark was found for net-of-recoveries ratios, claim frequency or severity, or general average share. Values below are market-level and not comparable with a single broker book without adjustment.

## Findings

### Benchmark table
| kpi | value_or_range | tier | as_of | source |
|---|---|---|---|---|
| Gross cargo loss ratio, Europe, UY 2015 | 68.5% (year 1) to about 80% (year 5) | market | IUMI 2023 report | [IUMI Global Marine Insurance Report 2023](https://iumi.com/wp-content/uploads/2024/12/Global-Marine-Insurance-Report-2023.pdf) |
| Gross cargo loss ratio, Europe, UY 2016-2018 | about 58% to 70% across development years 1-5 | market | IUMI 2023 report | [IUMI Global Marine Insurance Report 2023](https://iumi.com/wp-content/uploads/2024/12/Global-Marine-Insurance-Report-2023.pdf) |
| Gross cargo loss ratio, Europe, UY 2019-2022 | 44% (UY 2022, year 1) to 59% (UY 2019) | market | IUMI 2023 report | [IUMI Global Marine Insurance Report 2023](https://iumi.com/wp-content/uploads/2024/12/Global-Marine-Insurance-Report-2023.pdf) |
| Cargo loss ratio, Europe, recent | approximately 40% | market | 2025 | [Marine cargo insurance market continues to soften, reports IUMI](https://iumi.com/news/press-release/marine-cargo-insurance-market-continues-to-soften-reports-iumi/) |
| Cargo loss ratio, US, recent | around 40% | market | 2025 | [Marine cargo insurance market continues to soften, reports IUMI](https://iumi.com/news/press-release/marine-cargo-insurance-market-continues-to-soften-reports-iumi/) |
| Cargo loss ratio, Latin America | 40-50% | market | 2025 | [Marine cargo insurance market continues to soften, reports IUMI](https://iumi.com/news/press-release/marine-cargo-insurance-market-continues-to-soften-reports-iumi/) |
| Cargo loss ratio, Asia | just below 70% | market | 2025 | [Marine cargo insurance market continues to soften, reports IUMI](https://iumi.com/news/press-release/marine-cargo-insurance-market-continues-to-soften-reports-iumi/) |
| Cargo loss ratio, Europe, 2024 | described as exceptionally low (no figure) | market | 2024 | [Steady insurance markets for hull and cargo in 2024 (IUMI)](https://iumi.com/news/press-release/steady-insurance-markets-for-hull-and-cargo-in-2024-but-offshore-energy-business-is-challenged-headwinds-loom-for-all-markets-reports-iumi/) |
| Net-of-recoveries cargo loss ratio | not found | — | — | not found |
| Median / top quartile cargo loss ratio | not found | — | — | not found |
| Claim frequency, claim severity | not found | — | — | not found |
| General average adjustment duration | a number of years (no statistic) | qualitative | — | [Demystifying General Average (TT Club)](https://www.ttclub.com/fileadmin/uploads/tt-club/Migrated/media/files/tt-club/stop-loss/ttc-sl24-demystifying-general-average.pdf) |
| General average share of cargo incurred | not found | — | — | not found |

### Development pattern
In the IUMI European triangles, most underwriting years move only a few points after development year 2 (for example UY 2017 from 67.5% at year 2 to 68% at year 5), consistent with the owner's statement that cargo development is short ([IUMI Global Marine Insurance Report 2023](https://iumi.com/wp-content/uploads/2024/12/Global-Marine-Insurance-Report-2023.pdf)). IUMI's basis is gross premium with paid plus outstanding claims for Belgium, France, Germany, Netherlands, Italy and the UK (same source). IUMI's latest statistics page is the [Global Marine Insurance Report 2026 | IUMI](https://iumi.com/statistics/global-marine-insurance-report-2026-2/); figures above come from the 2023 report and 2025 press release.

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| Gross UY loss ratio benchmark | Incurred Loss Ratio and Gross Loss Ratio measures by year(raw.pas_policy.inception) | page context, sanity range |
| Short development | published.loss_claims_financial_detail valued_as_of | maturity filter (years older than 2 treated as mature, GA excluded) |

## Open questions
* Is the book weighted to a region (Europe, US, Asia) whose benchmark should be shown?
* Benchmarks are market ratios on insurer premium; a broker's client book may differ in premium basis.

## Sources
1. [IUMI Global Marine Insurance Report 2023](https://iumi.com/wp-content/uploads/2024/12/Global-Marine-Insurance-Report-2023.pdf) — IUMI, 2023
2. [Marine cargo insurance market continues to soften, reports IUMI](https://iumi.com/news/press-release/marine-cargo-insurance-market-continues-to-soften-reports-iumi/) — IUMI, 2025
3. [Steady insurance markets for hull and cargo in 2024 (IUMI)](https://iumi.com/news/press-release/steady-insurance-markets-for-hull-and-cargo-in-2024-but-offshore-energy-business-is-challenged-headwinds-loom-for-all-markets-reports-iumi/) — IUMI, 2024
4. [Global Marine Insurance Report 2026 | IUMI](https://iumi.com/statistics/global-marine-insurance-report-2026-2/) — IUMI, 2026
5. [Demystifying General Average (TT Club)](https://www.ttclub.com/fileadmin/uploads/tt-club/Migrated/media/files/tt-club/stop-loss/ttc-sl24-demystifying-general-average.pdf) — TT Club
