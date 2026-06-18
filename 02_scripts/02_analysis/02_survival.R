# ============================================================
# 生存分析（Kaplan-Meier + Cox 比例风险模型）
# ============================================================

library(tidyverse)
library(survival)
library(survminer)
source("02_scripts/00_setup/01_theme_config.R")
source("02_scripts/_utils/functions.R")

df <- readRDS("01_data/processed/data_clean.rds")

# ── 配置 ──
time_var    <- "survival_time"     # 随访时间
event_var   <- "event_status"      # 事件状态（0=删失, 1=事件）
x_vars      <- c("X1", "X2")
covariates  <- c("age", "sex")
cov_formula <- paste(covariates, collapse = " + ")

# ── Kaplan-Meier 曲线 ──
surv_obj <- Surv(df[[time_var]], df[[event_var]])

# 按暴露变量分组（以第一个暴露变量为例）
km_fit <- survfit(surv_obj ~ df[[x_vars[1]]], data = df)
p_km <- ggsurvplot(km_fit, data = df,
  pval = TRUE, conf.int = TRUE,
  risk.table = TRUE, risk.table.col = "strata",
  xlab = "Time (years)", ylab = "Survival probability",
  palette = journal_colors(2))

save_fig(p_km$plot, "03_results/figures/km_curve.pdf",
         width = "single", aspect = 1)

# ── Cox 回归 ──
results_list <- list()
for (x in x_vars) {
  formula <- paste("Surv(", time_var, ",", event_var, ") ~",
                   x, "+", cov_formula)
  model <- coxph(as.formula(formula), data = df)
  result <- extract_cox(model)
  result$exposure <- x
  results_list[[x]] <- result
}

results_cox <- bind_rows(results_list)
print_model_summary(results_cox, "Cox 比例风险模型")
write.csv(results_cox, "03_results/tables/survival_cox.csv", row.names = FALSE)

# ── 森林图 ──
library(forestplot)
# 按需绘制
