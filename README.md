# Comparative Effectiveness & Economic Impact of a Digital Metabolic Care Intervention (Synthetic Cohort, N = 15,000)

> **Disclaimer:** This repository uses synthetically generated data with a known ground-truth treatment effect. No real patient, protected health information (PHI), or employer data is included.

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
| Naive Unadjusted Comparison | -1.218 | (-1.248, -1.188) | -0.018 |
| **PSM (1:1) + DiD (Primary)** | **-1.199** | **(-1.235, -1.163)** | **+0.001** |
| IPTW (Stabilized) + DiD (Sensitivity) | -1.186 | (-1.218, -1.154) | +0.014 |

### Economic Endpoint: 12-Month Annual Medical Cost ($) | True Effect = -$2,400
| Method | Estimate | 95% CI | Bias vs. Truth |
| :--- | :---: | :---: | :---: |
| Naive Unadjusted Comparison | -$2,373.26 | (-$2,427.34, -$2,319.18) | +$26.74 |
| **PSM (1:1) + DiD (Primary)** | **-$2,385.48** | **(-$2,450.67, -$2,320.28)** | **+$14.52** |
| IPTW (Stabilized) + DiD (Sensitivity) | -$2,411.38 | (-$2,470.74, -$2,352.02) | -$11.38 |

## 1-Year Payer Budget Impact Summary (100,000-Member Plan)
Assumptions: 8% eligible T2D prevalence (8,000 eligible members), $2,385 gross annual medical savings per enrollee (from PSM + DiD), $1,200 annual program fee per enrollee ($1,185 net savings per enrollee).

| Scenario | Uptake Rate | Enrolled Members | Total Program Spend | Total Gross Savings | Net Plan Impact | ROI (%) | Net PMPM Impact |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| Conservative | 15% | 1,200 | $1,440,000 | $2,862,000 | $1,422,000 | 98.8% | -$1.19 |
| **Base Case** | **30%** | **2,400** | **$2,880,000** | **$5,724,000** | **$2,844,000** | **98.8%** | **-$2.37** |
| Optimistic | 45% | 3,600 | $4,320,000 | $8,586,000 | $4,266,000 | 98.8% | -$3.56 |

*Negative PMPM indicates net cost savings to the payer.*

## Covariate Balance Diagnostics (Love Plot)
1:1 nearest-neighbor propensity score matching (caliper = 0.2 SD of logit PS) brought all baseline covariates—including severe pre-match imbalances in HbA1c, SDoH risk, and baseline medical cost—well below the **|SMD| < 0.10** threshold.

![Covariate Balance Before and After 1:1 Propensity Score Matching](outputs/love_plot_psm_balance.png)

## Repository Structure
- `01_protocol_and_sap.md` — Concise Statistical Analysis Plan (SAP) following ISPOR/STaRT-RWE good practices
- `02_generate_synthetic_data.R` — Reproducible generation of a confounded longitudinal T2D cohort (N = 15,000)
- `03_psm_and_did_analysis.R` — Propensity score matching, covariate balance diagnostics, Love plot, and DiD estimation
- `04_sensitivity_analyses.R` — Stabilized IPTW robustness check across the full cohort
- `05_budget_impact_summary.R` — 1-year PMPM payer budget impact model
- `outputs/` — Generated Love plot and CSV summary tables

## How to Reproduce
```r
# Required packages: tidyverse, MatchIt, cobalt, lmtest, sandwich, broom
source("02_generate_synthetic_data.R")
source("03_psm_and_did_analysis.R")
source("04_sensitivity_analyses.R")
source("05_budget_impact_summary.R")
