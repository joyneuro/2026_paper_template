# ============================================================
# 剂量反应分析 — 限制性立方样条 (RCS)
# ============================================================
# 适用场景：
#   研究暴露与结局的非线性关系，如 BMI 与死亡率、膳食与慢病
#   几乎所有 UK Biobank 营养/环境流行病学论文必备
#
# 案例：BMI 与全因死亡风险的剂量反应关系
#   X = bmi（连续暴露）, Y = mortality（时间-事件结局）
#   → 自动检验非线性，输出 RCS 曲线图
#
# 依赖: rms, survival
# ============================================================

library(tidyverse)
library(rms)
library(survival)
source("02_scripts/00_setup/01_theme_config.R")

df <- readRDS("01_data/processed/data_clean.rds")

# ── 配置 ──
x_var       <- "bmi"                  # 连续暴露变量
time_var    <- "survival_time"        # 随访时间（生存分析）
event_var   <- "event_status"         # 事件状态（0=删失, 1=事件）
y_cont      <- "Y_cont1"              # 或连续结局（不用生存时）
covariates  <- c("age", "sex", "smoking")
knots       <- 3                      # 结点数（3 或 4，3 更常用）
ref_value   <- NULL                   # 参考值（NULL = 使用中位数）

# ── 数据准备 ──
df <- df[complete.cases(df[, c(x_var, covariates)]), ]
cat("📊 分析样本:", nrow(df), "\n")

# 设置参考值
if (is.null(ref_value)) ref_value <- median(df[[x_var]], na.rm = TRUE)

# ── 方法 1: RCS + Cox 回归（生存结局） ──
cat("\n═══ RCS + Cox 回归（生存结局） ═══\n\n")

dd <- datadist(df)
dd$limits[x_var][2] <- ref_value  # 设置参考值
options(datadist = "dd")

# 拟合 RCS-Cox 模型
formula_rcs <- as.formula(paste0(
  "Surv(", time_var, ",", event_var, ") ~ rcs(", x_var, ",", knots, ") + ",
  paste(covariates, collapse = " + ")
))
model_rcs <- cph(formula_rcs, data = df, x = TRUE, y = TRUE, surv = TRUE)

# 非线性检验
anova_rcs <- anova(model_rcs)
p_nonlinear <- anova_rcs[2, 3]  # 非线性项的 P 值
cat(sprintf("  非线性检验 P = %.4f\n", p_nonlinear))

# 预测 HR
pred_data <- data.frame(
  x_seq = seq(min(df[[x_var]], na.rm = TRUE),
              max(df[[x_var]], na.rm = TRUE), length.out = 100)
)
names(pred_data)[1] <- x_var

# 协变量设为均值
for (cv in covariates) {
  if (is.numeric(df[[cv]])) {
    pred_data[[cv]] <- mean(df[[cv]], na.rm = TRUE)
  } else {
    pred_data[[cv]] <- names(sort(table(df[[cv]]), decreasing = TRUE))[1]
  }
}

pred <- predict(model_rcs, newdata = pred_data, se.fit = TRUE, type = "adjto")
pred_data$hr <- exp(pred[[1]])
pred_data$ci_low <- exp(pred[[1]] - 1.96 * pred[[2]])
pred_data$ci_high <- exp(pred[[1]] + 1.96 * pred[[2]])

# ── RCS 曲线图 ──
p_rcs <- ggplot(pred_data, aes(x = .data[[x_var]], y = hr)) +
  geom_ribbon(aes(ymin = ci_low, ymax = ci_high), fill = "#4DBBD5", alpha = 0.3) +
  geom_line(color = "#E64B35", linewidth = 0.8) +
  geom_hline(yintercept = 1, linetype = "dashed", color = "gray50") +
  geom_rug(data = df, aes(x = .data[[x_var]]), y = 1, sides = "b",
           alpha = 0.1, length = unit(0.02, "npc")) +
  labs(title = paste0("Dose-Response: ", x_var, " (P-nonlinear = ", round(p_nonlinear, 4), ")"),
       x = x_var, y = "Hazard Ratio (95% CI)")

save_fig(p_rcs, "03_results/figures/dose_response_rcs.pdf",
         width = "single", aspect = 4/3)
cat("  ✅ 已保存: 03_results/figures/dose_response_rcs.pdf\n")

# ── 方法 2: RCS + 线性回归（连续结局） ──
cat("\n═══ RCS + 线性回归（连续结局） ═══\n\n")

formula_ols <- as.formula(paste0(
  y_cont, " ~ rcs(", x_var, ",", knots, ") + ",
  paste(covariates, collapse = " + ")
))
model_ols <- ols(formula_ols, data = df)

# 预测
pred2 <- predict(model_ols, newdata = pred_data, se.fit = TRUE)
pred_data$y_pred <- pred2[[1]]
pred_data$y_ci_low <- pred2[[1]] - 1.96 * pred2[[2]]
pred_data$y_ci_high <- pred2[[1]] + 1.96 * pred2[[2]]

p_ols <- ggplot(pred_data, aes(x = .data[[x_var]], y = y_pred)) +
  geom_ribbon(aes(ymin = y_ci_low, ymax = y_ci_high), fill = "#00A087", alpha = 0.3) +
  geom_line(color = "#374E55", linewidth = 0.8) +
  labs(title = paste0("Dose-Response: ", x_var, " → ", y_cont),
       x = x_var, y = paste0(y_cont, " (adjusted)"))

save_fig(p_ols, "03_results/figures/dose_response_linear.pdf",
         width = "single", aspect = 4/3)
cat("  ✅ 已保存: 03_results/figures/dose_response_linear.pdf\n")

# ── 结果汇总 ──
cat(sprintf("\n📋 剂量反应分析完成\n"))
cat(sprintf("  暴露: %s\n", x_var))
cat(sprintf("  结局: %s / %s\n", time_var, event_var))
cat(sprintf("  结点数: %d\n", knots))
cat(sprintf("  参考值: %.2f\n", ref_value))
cat(sprintf("  非线性 P: %.4f\n", p_nonlinear))
cat(sprintf("  样本量: %d\n", nrow(df)))
