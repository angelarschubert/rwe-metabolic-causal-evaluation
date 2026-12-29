# 03_psm_and_did_analysis.R
# Primary Causal Analysis: 1:1 Nearest-Neighbor PSM + Difference-in-Differences (DiD)
# Includes covariate balance diagnostics, Love plot, and robust standard errors

library(tidyverse)
library(MatchIt)
library(cobalt)
library(lmtest)
library(sandwich)
library(broom)

# 1. Load synthetic cohort
cohort <- read_csv("data/synthetic_t2d_cohort.csv", show_col_types = FALSE)

# Ensure output directory exists
if (!dir.exists("outputs")) dir.create("outputs")

# 2. Naive unadjusted comparison (shows bias from confounding)
naive_hba1c <- lm(delta_hba1c ~ treatment, data = cohort)
naive_cost  <- lm(delta_cost ~ treatment, data = cohort)

cat("\n--- Naive Unadjusted Comparison (Biased) ---\n")
cat("HbA1c ATT (pp):", round(coef(naive_hba1c)["treatment"], 3), "\n")
cat("Annual Cost ATT ($):", round(coef(naive_cost)["treatment"], 0), "\n")

# 3. Propensity Score Matching (1:1 nearest neighbor, caliper = 0.2 * SD of logit PS)
ps_formula <- treatment ~ age + female + sdoh_risk_index +
  baseline_hba1c + charlson_score + bmi + baseline_annual_cost

m_out <- matchit(
  ps_formula,
  data = cohort,
  method = "nearest",
  distance = "glm",
  link = "logit",
  caliper = 0.2,
  std.caliper = TRUE,
  replace = FALSE
)

print(summary(m_out, un = TRUE))

# 4. Generate and save Love plot (Standardized Mean Differences pre/post matching)
love_p <- love.plot(
  m_out,
  thresholds = c(m = 0.10),
  abs = TRUE,
  binary = "std",
  var.order = "unadjusted",
  title = "Covariate Balance Before & After 1:1 Propensity Score Matching",
  sample.names = c("Unmatched Cohort", "Matched Cohort")
) +
  theme_minimal(base_size = 12)

ggsave("outputs/love_plot_psm_balance.png", love_p, width = 8, height = 5, dpi = 300)

# 5. Extract matched cohort and run Difference-in-Differences (DiD)
matched_data <- match.data(m_out)

# Cluster-robust SEs at the matched subclass (pair) level
did_hba1c <- lm(delta_hba1c ~ treatment, data = matched_data)
did_hba1c_res <- coeftest(did_hba1c, vcov = vcovCL, cluster = ~subclass)

did_cost <- lm(delta_cost ~ treatment, data = matched_data)
did_cost_res <- coeftest(did_cost, vcov = vcovCL, cluster = ~subclass)

cat("\n--- Primary Analysis: 1:1 PSM + DiD ---\n")
print(did_hba1c_res)
print(did_cost_res)

# 6. Save summary table for README / reporting
extract_row <- function(model_res, label, outcome, truth) {
  est <- model_res["treatment", "Estimate"]
  se  <- model_res["treatment", "Std. Error"]
  tibble(
    method = label,
    outcome = outcome,
    estimate = round(est, 3),
    ci_low = round(est - 1.96 * se, 3),
    ci_high = round(est + 1.96 * se, 3),
    true_att = truth,
    bias = round(est - truth, 3)
  )
}

naive_hba1c_res <- coeftest(naive_hba1c, vcov = vcovHC(naive_hba1c, type = "HC2"))
naive_cost_res  <- coeftest(naive_cost, vcov = vcovHC(naive_cost, type = "HC2"))

results_tbl <- bind_rows(
  extract_row(naive_hba1c_res, "Naive Unadjusted", "HbA1c (pp)", -1.20),
  extract_row(did_hba1c_res,   "PSM (1:1) + DiD",  "HbA1c (pp)", -1.20),
  extract_row(naive_cost_res,  "Naive Unadjusted", "Annual Cost ($)", -2400),
  extract_row(did_cost_res,    "PSM (1:1) + DiD",  "Annual Cost ($)", -2400)
)

write_csv(results_tbl, "outputs/psm_did_results.csv")
cat("\nSaved outputs/psm_did_results.csv and outputs/love_plot_psm_balance.png\n")
