# 04_sensitivity_analyses.R
# Sensitivity Analysis: Stabilized Inverse Probability of Treatment Weighting (IPTW)
# Evaluates robustness across the full cohort (N = 15,000)

library(tidyverse)
library(lmtest)
library(sandwich)

cohort <- read_csv("data/synthetic_t2d_cohort.csv", show_col_types = FALSE)
if (!dir.exists("outputs")) dir.create("outputs")

# 1. Estimate propensity scores on full cohort
ps_model <- glm(
  treatment ~ age + female + sdoh_risk_index +
    baseline_hba1c + charlson_score + bmi + baseline_annual_cost,
  data = cohort,
  family = binomial(link = "logit")
)

cohort <- cohort %>%
  mutate(
    ps = predict(ps_model, type = "response"),
    # Stabilized IPTW weights
    p_treat = mean(treatment),
    sw = if_else(treatment == 1, p_treat / ps, (1 - p_treat) / (1 - ps)),
    # Trim extreme weights at 1st and 99th percentiles for stability
    sw_trimmed = pmin(pmax(sw, quantile(sw, 0.01)), quantile(sw, 0.99))
  )

cat("Weight Summary (Trimmed Stabilized IPTW):\n")
print(summary(cohort$sw_trimmed))

# 2. Weighted DiD regressions with HC2 robust standard errors
iptw_hba1c <- lm(delta_hba1c ~ treatment, data = cohort, weights = sw_trimmed)
iptw_hba1c_res <- coeftest(iptw_hba1c, vcov = vcovHC(iptw_hba1c, type = "HC2"))

iptw_cost <- lm(delta_cost ~ treatment, data = cohort, weights = sw_trimmed)
iptw_cost_res <- coeftest(iptw_cost, vcov = vcovHC(iptw_cost, type = "HC2"))

cat("\n--- Sensitivity Analysis: Stabilized IPTW + DiD ---\n")
print(iptw_hba1c_res)
print(iptw_cost_res)

# 3. Export summary table
extract_row <- function(model_res, outcome, truth) {
  est <- model_res["treatment", "Estimate"]
  se  <- model_res["treatment", "Std. Error"]
  tibble(
    method = "IPTW (Stabilized) + DiD",
    outcome = outcome,
    estimate = round(est, 3),
    ci_low = round(est - 1.96 * se, 3),
    ci_high = round(est + 1.96 * se, 3),
    true_att = truth,
    bias = round(est - truth, 3)
  )
}

sens_tbl <- bind_rows(
  extract_row(iptw_hba1c_res, "HbA1c (pp)", -1.20),
  extract_row(iptw_cost_res,  "Annual Cost ($)", -2400)
)

write_csv(sens_tbl, "outputs/iptw_sensitivity_results.csv")
cat("\nSaved outputs/iptw_sensitivity_results.csv\n")
