# ============================================================
# 分层 / 交互分析
# ============================================================

library(tidyverse)
source("02_scripts/_utils/functions.R")

df <- readRDS("01_data/processed/data_clean.rds")

# ── 配置 ──
x_var       <- "X1"
y_var       <- "Y_cont1"
covariates  <- c("age", "sex")
cov_formula <- paste(covariates, collapse = " + ")
stratify_vars <- c("sex", "age_group", "bmi_cat")  # 分层变量

# ── 交互检验 ──
cat("═══ 交互作用检验 ═══\n\n")
for (s in stratify_vars) {
  formula <- paste(y_var, "~", x_var, "*", s, "+", cov_formula)
  model <- lm(as.formula(formula), data = df)
  anova_result <- anova(model)
  interaction_p <- anova_result[paste(x_var, ":", s, sep = ""), "Pr(>F)"]
  if (is.na(interaction_p)) interaction_p <- anova_result[paste(s, ":", x_var, sep = ""), "Pr(>F)"]
  cat(sprintf("  %s × %s : P = %.4f\n", x_var, s, interaction_p))
}

# ── 分层分析 ──
cat("\n═══ 分层分析 ═══\n\n")
results_list <- list()
for (s in stratify_vars) {
  levels <- unique(df[[s]][!is.na(df[[s]])])
  for (lv in levels) {
    sub <- df[df[[s]] == lv, ]
    if (nrow(sub) < 10) next
    formula <- paste(y_var, "~", x_var, "+", cov_formula)
    model <- lm(as.formula(formula), data = sub)
    result <- extract_lm(model)
    result$stratify_var <- s
    result$stratify_level <- as.character(lv)
    results_list[[paste(s, lv, sep = "_")]] <- result
  }
}

results_subgroup <- bind_rows(results_list)
write.csv(results_subgroup, "03_results/tables/subgroup_analysis.csv", row.names = FALSE)
print_model_summary(results_subgroup, "分层分析结果")
