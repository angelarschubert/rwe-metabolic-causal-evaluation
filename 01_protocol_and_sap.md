```markdown
# Statistical Analysis Plan (SAP)
**Study Title:** Comparative Effectiveness and 12-Month Economic Impact of a Digital Metabolic Care Program in Adults with Type 2 Diabetes  
**Study Design:** Retrospective Observational Cohort (Quasi-Experimental DiD with Propensity Score Matching)  
**Reporting Framework:** STaRT-RWE / ISPOR Good Practices for Observational Studies  

## 1. Study Population & Cohorts
* **Index Date:** Program enrollment date (Treatment) or matched calendar quarter (Control).
* **Baseline Period:** 12 months pre-index (covariate capture, pre-period HbA1c, and medical costs).
* **Follow-Up Period:** 12 months post-index.
* **Cohort Size:** N = 15,000 synthetic adults (Age 18–75) with baseline HbA1c >= 7.0%.

## 2. Exposure & Comparator
* **Intervention (`treatment = 1`):** Enrolled in digital metabolic care program (continuous coaching + remote monitoring).
* **Comparator (`treatment = 0`):** Usual care (standard outpatient primary care/endocrinology).

## 3. Outcomes
* **Primary Clinical Endpoint:** Change in HbA1c (percentage points) from baseline to 12-month follow-up.
* **Primary Economic Endpoint:** Change in annualized total allowed medical expenditure (USD) from baseline to 12-month follow-up.

## 4. Baseline Confounders (Propensity Score Model)
Logistic regression estimating $P(\text{Treatment}=1 \mid X)$ using:
* Demographics: `age`, `female`, `sdoh_risk_index` (0–10 composite)
* Clinical baseline: `baseline_hba1c`, `charlson_score`, `bmi`
* Pre-index utilization: `baseline_annual_cost`

## 5. Primary Causal Strategy & Balance Criteria
* **Matching:** 1:1 nearest-neighbor matching without replacement on the logit of the propensity score with a caliper of **0.2 × SD(logit PS)**.
* **Balance Threshold:** Absolute Standardized Mean Difference (**|SMD| < 0.10**) across all baseline covariates post-matching, visualized via a Love plot.
* **Estimation:** Difference-in-Differences (DiD) regression with robust (HC2/clustered) standard errors estimated on the matched cohort.

## 6. Sensitivity Analyses
1. **IPTW:** Stabilized Inverse Probability of Treatment Weighting on the full cohort (N = 15,000) to confirm findings are not driven by unmatched exclusions.
2. **Ground-Truth Benchmark:** Compare estimated Average Treatment Effect on the Treated (ATT) directly against the known data-generating parameter ($\Delta \text{HbA1c} = -1.20$ pp).
