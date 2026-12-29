# 05_budget_impact_summary.R
# 1-Year Payer Budget Impact Summary (PMPM)
# Translates causal cost savings into total plan & PMPM net impact across uptake scenarios

library(tidyverse)

if (!dir.exists("outputs")) dir.create("outputs")

# Pull primary PSM + DiD cost estimate if available; otherwise use benchmark
if (file.exists("outputs/psm_did_results.csv")) {
  psm_res <- read_csv("outputs/psm_did_results.csv", show_col_types = FALSE)
  annual_gross_savings <- psm_res %>%
    filter(method == "PSM (1:1) + DiD", outcome == "Annual Cost ($)") %>%
    pull(estimate) %>%
    abs()
} else {
  annual_gross_savings <- 2400
}

# Hypothetical health plan assumptions (100,000 covered lives)
total_plan_members     <- 100000
t2d_eligible_prevalence <- 0.08    # 8% eligible adults with T2D & HbA1c >= 7.0%
eligible_members       <- total_plan_members * t2d_eligible_prevalence
annual_program_cost    <- 1200     # Digital metabolic care PMPY fee per enrollee ($100/mo)

# Uptake scenarios: Conservative (15%), Base (30%), Optimistic (45%)
bia_table <- tibble(
  scenario = c("Conservative", "Base Case", "Optimistic"),
  uptake_rate = c(0.15, 0.30, 0.45),
  gross_savings_per_enrollee = round(annual_gross_savings, 0),
  program_cost_per_enrollee = annual_program_cost
) %>%
  mutate(
    enrolled_members = round(eligible_members * uptake_rate),
    net_savings_per_enrollee = gross_savings_per_enrollee - program_cost_per_enrollee,
    total_program_spend = enrolled_members * program_cost_per_enrollee,
    total_gross_savings = enrolled_members * gross_savings_per_enrollee,
    net_plan_impact = total_gross_savings - total_program_spend,
    roi_pct = round((net_plan_impact / total_program_spend) * 100, 1),
    # Plan-wide Per-Member-Per-Month (PMPM) net savings (negative = cost-saving to payer)
    net_pmpm_impact = round(-net_plan_impact / (total_plan_members * 12), 2)
  )

cat("\n--- 1-Year Payer Budget Impact Summary (100,000-Member Plan) ---\n")
print(bia_table)

write_csv(bia_table, "outputs/budget_impact_summary.csv")
cat("\nSaved outputs/budget_impact_summary.csv\n")
