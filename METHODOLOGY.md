# Methodology & Data Governance

## 1. Sample & Sources
- Data compiled from publicly available HKEXnews allotment results and historical daily closing prices.
- Excludes SPACs, transfers from GEM to Main Board, and listings by introduction.

## 2. Cornerstone Investor Taxonomy
Defined in `data/taxonomy.csv` to separate independent long-term/strategic conviction (`Global_Long_Only_SWF`, `Strategic_Corporate`) from passive or affiliated anchoring (`Local_PE_Other`, `None`).

## 3. Robustness Check
- Full sample is compared against an `Excl. Mega IPOs` subset (proceeds < HK$10B) to test whether headline results are driven by a few large A+H deals.

## 4. Limitations
- Small initial sample size; results indicate correlation rather than causation.
- Does not yet control for sector-level beta or concurrent macro liquidity shifts.