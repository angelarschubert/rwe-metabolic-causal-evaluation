# Comparative Effectiveness & Economic Impact of a Digital Metabolic Care Intervention (Synthetic Cohort, N = 15,000)

> **Disclaimer:** This repository uses 100% synthetically generated data with a known ground-truth treatment effect. No real patient, protected health information (PHI), or employer data is included.

## Executive Summary
This portfolio project demonstrates an end-to-end **Real-World Evidence (RWE) & HEOR causal evaluation** of a digital metabolic/diabetes care intervention compared to usual care across a confounded observational cohort of 15,000 adults with Type 2 Diabetes (T2D).

- **Research Question:** Does enrollment in a high-touch digital metabolic care program reduce HbA1c and lower 12-month all-cause medical expenditure compared to usual care?
- **Primary Methods:** 1:1 Nearest-Neighbor **Propensity Score Matching (PSM)** paired with **Difference-in-Differences (DiD)** to address both baseline selection bias and time-invariant confounding.
- **Sensitivity Analysis:** **Inverse Probability of Treatment Weighting (IPTW)** with stabilized weights.
- **Economic Translation:** 1-year **Per-Member-Per-Month (PMPM) Budget Impact** framework with conservative, base, and optimistic uptake scenarios.

## Key Results (Synthetic Ground Truth Recovery)

### Clinical Endpoint: 12-Month HbA1c Change (pp) | True Effect = -1.20 pp
| Method | Estimate | 95% CI | Bias vs. Truth |
| :--- | :---: | :---: | :---: |
| Naive Unadjusted Comparison | -1.22 | (-1.25, -1.19) | -0.02 |
| **PSM (1:1) + DiD (Primary)** | -1.20 | (-1.24, -1.16)* | ~0.00 |
| IPTW + DiD (Sensitivity) | *[paste from iptw_sensitivity_results.csv]* | *[paste CI]* | ~0.00 |

*\*Verify upper bound in `outputs/psm_did_results.csv` before committing.*

### Economic Endpoint: 12-Month Annual Medical Cost ($) | True Effect = -$2,400
| Method | Estimate | 95% CI | Bias vs. Truth |
| :--- | :---: | :---: | :---: |
| **PSM (1:1) + DiD (Primary)** | -$2,373 | (-$2,427, -$2,319) | +$27 |
| IPTW + DiD (Sensitivity) | *[paste from iptw_sensitivity_results.csv]* | *[paste CI]* | — |

## Covariate Balance Diagnostics (Love Plot)
1:1 nearest-neighbor propensity score matching (caliper = 0.2 SD of logit PS) brought all baseline covariates—including severe pre-match imbalances in HbA1c, SDoH risk, and baseline medical cost—well below the **|SMD| < 0.10** threshold.

![Covariate Balance Before and After 1:1 Propensity Score Matching](outputs/love_plot_psm_balance.png)

## Repository Structure
- `01_protocol_and_sap.md` — Concise Statistical Analysis Plan (SAP) following ISPOR/STaRT-RWE good practices
- `02_generate_synthetic_data.R` — Reproducible generation of a confounded longitudinal T2D cohort (N = 15,000)
- `03_psm_and_did_analysis.R` — Propensity score matching, covariate balance diagnostics, Love plot, and DiD estimation
- `04_sensitivity_analyses.R` — Stabilized IPTW robustness check across the full cohort
- `05_budget_impact_summary.R` — 1-year PMPM payer budget impact model

## How to Reproduce
```r
# Required packages: tidyverse, MatchIt, cobalt, lmtest, sandwich, broom
source("02_generate_synthetic_data.R")
source("03_psm_and_did_analysis.R")
source("04_sensitivity_analyses.R")
source("05_budget_impact_summary.R")
