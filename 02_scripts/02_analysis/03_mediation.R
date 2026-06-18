# ============================================================
# 中介分析
# ============================================================
# 方法：mediation 包 + lavaan SEM

library(tidyverse)
library(mediation)
library(lavaan)
source("02_scripts/_utils/functions.R")

df <- readRDS("01_data/processed/data_clean.rds")

# ── 配置 ──
x_var       <- "X1"           # 暴露变量
m_var       <- "M1"           # 中介变量
y_var       <- "Y_cont1"      # 结局变量
covariates  <- c("age", "sex")
cov_formula <- paste(covariates, collapse = " + ")

# ── 方法1: mediation 包（经典 Baron & Kenny 方法） ──
# 路径 a: X → M
model_a <- lm(as.formula(paste(m_var, "~", x_var, "+", cov_formula)), data = df)
# 路径 b: M → Y（控制 X）
model_b <- lm(as.formula(paste(y_var, "~", m_var, "+", x_var, "+", cov_formula)), data = df)

# 中介效应
med <- mediate(model_a, model_b, treat = x_var, mediator = m_var,
               boot = TRUE, sims = 1000)
summary(med)

# 保存结果
med_result <- data.frame(
  effect = c("ACME", "ADE", "Total Effect", "Prop. Mediated"),
  estimate = c(med$d0, med$z0, med$tau.coef, med$n0),
  ci_low = c(med$d0.ci[1], med$z0.ci[1], med$tau.ci[1], med$n0.ci[1]),
  ci_high = c(med$d0.ci[2], med$z0.ci[2], med$tau.ci[2], med$n0.ci[2]),
  p = c(med$d0.p, med$z0.p, med$tau.p, med$n0.p)
)
write.csv(med_result, "03_results/tables/mediation_mediate.csv", row.names = FALSE)

# ── 方法2: lavaan SEM ──
model_sem <- paste0(
  "# Path a\n  ", m_var, " ~ a * ", x_var, "\n",
  "# Path b\n  ", y_var, " ~ b * ", m_var, " + c * ", x_var, "\n",
  "# Indirect effect\n  indirect := a * b\n",
  "# Total effect\n  total := a * b + c"
)

fit <- sem(model_sem, data = df)
summary(fit, fit.measures = TRUE, standardized = TRUE)
parameterEstimates(fit) %>%
  filter(op %in% c("~", ":=")) %>%
  write.csv("03_results/tables/mediation_sem.csv", row.names = FALSE)

cat("✅ 中介分析完成\n")
