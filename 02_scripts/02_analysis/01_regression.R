# ============================================================
# 线性 / 逻辑回归
# ============================================================

library(tidyverse)
source("02_scripts/_utils/functions.R")

df <- readRDS("01_data/processed/data_clean.rds")

# ── 配置 ──
x_vars      <- c("X1", "X2")                    # 暴露变量
y_continuous <- c("Y_cont1", "Y_cont2")         # 连续结局
y_binary    <- c("Y_bin1")                       # 二分类结局
covariates  <- c("age", "sex")                   # 协变量
cov_formula <- paste(covariates, collapse = " + ")

# ── 线性回归（连续结局） ──
results_list <- list()
for (y in y_continuous) {
  for (x in x_vars) {
    formula <- paste(y, "~", x, "+", cov_formula)
    model <- lm(as.formula(formula), data = df)
    result <- extract_lm(model)
    result$outcome <- y
    result$exposure <- x
    results_list[[paste(y, x, sep = "_")]] <- result
  }
}

results_linear <- bind_rows(results_list)
print_model_summary(results_linear, "线性回归结果")
write.csv(results_linear, "03_results/tables/regression_linear.csv", row.names = FALSE)

# ── 逻辑回归（二分类结局） ──
results_list <- list()
for (y in y_binary) {
  for (x in x_vars) {
    formula <- paste(y, "~", x, "+", cov_formula)
    model <- glm(as.formula(formula), data = df, family = binomial())
    result <- extract_glm(model)
    result$outcome <- y
    result$exposure <- x
    results_list[[paste(y, x, sep = "_")]] <- result
  }
}

results_logistic <- bind_rows(results_list)
print_model_summary(results_logistic, "逻辑回归结果")
write.csv(results_logistic, "03_results/tables/regression_logistic.csv", row.names = FALSE)
