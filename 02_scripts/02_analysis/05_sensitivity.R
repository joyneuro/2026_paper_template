# ============================================================
# 敏感性分析
# ============================================================

library(tidyverse)
library(mice)
source("02_scripts/_utils/functions.R")

df <- readRDS("01_data/processed/data_clean.rds")

# ── 配置 ──
x_var      <- "X1"
y_var      <- "Y_cont1"
covariates <- c("age", "sex")
cov_formula <- paste(covariates, collapse = " + ")

# ── 1. 完整病例分析 vs 多重插补 ──
# 完整病例
model_cc <- lm(as.formula(paste(y_var, "~", x_var, "+", cov_formula)),
               data = df)
result_cc <- extract_lm(model_cc)
result_cc$analysis <- "Complete case"

# 多重插补（如果存在缺失）
imp_vars <- c(x_var, y_var, covariates)
imp_vars <- imp_vars[imp_vars %in% names(df)]
missing_count <- sum(complete.cases(df[, imp_vars]))

if (missing_count < nrow(df)) {
  cat("⚠️  检测到缺失数据，执行多重插补...\n")
  imp <- mice(df[, imp_vars], m = 5, maxit = 10, seed = 123, printFlag = FALSE)
  model_mi <- with(imp, lm(as.formula(paste(y_var, "~", x_var, "+", cov_formula))))
  result_mi <- pool(model_mi)
  result_imp <- data.frame(
    variable = result_mi$pooled$term,
    estimate = result_mi$pooled$estimate,
    se = result_mi$pooled$se,
    p = result_mi$pooled$p.value
  )
  result_imp$analysis <- "MI"
} else {
  cat("✅ 无缺失数据，跳过 MI\n")
  result_imp <- result_cc
  result_imp$analysis <- "MI (no missing)"
}

# ── 2. 模型变换 ──
# 不同调整方案
model_specs <- list(
  "Minimal"   = paste(y_var, "~", x_var),
  "Adjusted"  = paste(y_var, "~", x_var, "+", cov_formula),
  "Full"      = paste(y_var, "~", x_var, "+", cov_formula, "+ additional_cov")
)

sensitivity_list <- list()
for (name in names(model_specs)) {
  model <- lm(as.formula(model_specs[[name]]), data = df)
  result <- extract_lm(model)
  result$model <- name
  sensitivity_list[[name]] <- result
}
sensitivity_results <- bind_rows(sensitivity_list)

# ── 保存 ──
write.csv(sensitivity_results, "03_results/tables/sensitivity_models.csv", row.names = FALSE)
print_model_summary(sensitivity_results, "敏感性分析: 不同调整方案对比")
cat("✅ 敏感性分析完成\n")
