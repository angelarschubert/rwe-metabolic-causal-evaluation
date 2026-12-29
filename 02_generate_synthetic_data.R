# 02_generate_synthetic_data.R
# Generates a confounded longitudinal synthetic T2D cohort (N = 15,000)
# True ATT: -1.20 percentage points HbA1c, -$2,400 annual medical cost

library(tidyverse)

set.seed(2027)
n <- 15000

# 1. Baseline demographics & clinical risk
cohort <- tibble(
  patient_id = 1:n,
  age = round(rnorm(n, mean = 54, sd = 11)),
  female = rbinom(n, 1, 0.52),
  sdoh_risk_index = pmin(pmax(round(rnorm(n, mean = 4.5, sd = 2.0), 1), 0), 10),
  charlson_score = rpois(n, lambda = 1.6),
  bmi = pmax(rnorm(n, mean = 32.5, sd = 5.5), 18.5),
  baseline_hba1c = pmin(pmax(round(rnorm(n, mean = 8.8, sd = 1.4), 2), 7.0), 14.0)
) %>%
  mutate(
    # Baseline annual medical cost driven by risk profile
    baseline_annual_cost = round(pmax(
      4500 +
        950 * (baseline_hba1c - 7.0) +
        1400 * charlson_score +
        320 * sdoh_risk_index +
        rnorm(n, 0, 1800),
      1500
    ), 2),
    # Confounded treatment assignment (higher HbA1c & lower SDoH barrier more likely to enroll)
    ps_logit = -1.2 +
      0.55 * (baseline_hba1c - 8.5) -
      0.22 * (sdoh_risk_index - 4.5) +
      0.18 * charlson_score -
      0.015 * (age - 54),
    true_ps = plogis(ps_logit),
    treatment = rbinom(n, 1, true_ps)
  )

# 2. Generate 12-month follow-up outcomes (True ATT: -1.20 HbA1c, -$2,400 cost)
true_att_hba1c <- -1.20
true_att_cost  <- -2400

cohort <- cohort %>%
  mutate(
    # Secular trend + regression to the mean + true treatment effect
    followup_hba1c = round(pmax(
      baseline_hba1c - 0.25 +
        true_att_hba1c * treatment +
        0.04 * sdoh_risk_index +
        rnorm(n, 0, 0.90),
      5.0
    ), 2),
    delta_hba1c = followup_hba1c - baseline_hba1c,
    followup_annual_cost = round(pmax(
      baseline_annual_cost + 350 + # 350 secular medical inflation trend
        true_att_cost * treatment +
        150 * charlson_score +
        rnorm(n, 0, 1600),
      1200
    ), 2),
    delta_cost = followup_annual_cost - baseline_annual_cost
  )

# Save dataset
if (!dir.exists("data")) dir.create("data")
write_csv(cohort, "data/synthetic_t2d_cohort.csv")

cat("Saved data/synthetic_t2d_cohort.csv | N =", nrow(cohort),
    "| Treated =", sum(cohort$treatment),
    "| Control =", sum(1 - cohort$treatment), "\n")
