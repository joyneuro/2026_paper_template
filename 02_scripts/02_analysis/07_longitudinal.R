# ============================================================
# 纵向数据分析 — 线性混合模型 (LMM)
# ============================================================
# 适用场景：
#   ABCD 多波次追踪数据（4 个时间点）
#   UKB 重复测量（如基线 + 随访 + 影像）
#   研究随时间的变化轨迹、分组间变化差异
#
# 案例 1（ABCD）：年龄对认知得分的纵向影响，性别差异
#   数据：wave 1~4，每个参与者多次测量
#   → 随机截距 + 随机斜率模型
#
# 案例 2（UKB）：BMI 随时间变化，生活方式分组
#   数据：基线 + 首次随访 + 影像访视
#   → 时间 × 分组交互
#
# 依赖: lme4, lmerTest, nlme
# ============================================================

library(tidyverse)
library(lme4)
library(lmerTest)
source("02_scripts/00_setup/01_theme_config.R")

df <- readRDS("01_data/processed/data_clean.rds")

# ── 配置 ──
y_var       <- "cognitive_score"       # 纵向结局
time_var    <- "visit_year"            # 时间变量（连续，如年）
group_var   <- "sex"                   # 分组变量（如 sex / exposure）
subject_id  <- "eid"                   # 参与者 ID
covariates  <- c("age_bl", "income")   # 基线协变量（不随时间变化）

# ── 数据准备 ──
# 确保数据为长格式（每个参与者多行）
cat("📊 数据:", n_distinct(df[[subject_id]]), "个参与者,",
    nrow(df), "条观测\n")

# ── 模型 1: 随机截距模型 ──
# 每个参与者有自己独立的基线水平
cat("\n═══ 模型 1: 随机截距 ═══\n\n")

formula_ri <- as.formula(paste0(
  y_var, " ~ ", time_var, " + ", group_var, " + ", time_var, ":", group_var, " + ",
  paste(covariates, collapse = " + "),
  " + (1 | ", subject_id, ")"
))

model_ri <- lmer(formula_ri, data = df)
summary(model_ri)

# 时间 × 分组交互检验
anova_ri <- anova(model_ri)
interaction_p <- tail(anova_ri$`Pr(>F)`, 1)
cat(sprintf("\n  ⏱️  时间 × %s 交互 P = %.4f\n", group_var, interaction_p))

# ── 模型 2: 随机截距 + 随机斜率 ──
# 每个参与者有自己的变化轨迹（推荐，更灵活）
cat("\n═══ 模型 2: 随机截距 + 随机斜率 ═══\n\n")

formula_rs <- as.formula(paste0(
  y_var, " ~ ", time_var, " * ", group_var, " + ",
  paste(covariates, collapse = " + "),
  " + (1 + ", time_var, " | ", subject_id, ")"
))

model_rs <- lmer(formula_rs, data = df)
summary(model_rs)

# ── 模型比较（LRT 检验） ──
lrt <- anova(model_ri, model_rs, refit = FALSE)
cat(sprintf("\n  LRT 检验: 随机斜率是否必要 P = %.4f\n", lrt$`Pr(>Chisq)`[2]))

# ── 预测边际均值 ──
# 展示不同组别随时间的变化轨迹
pred_new <- expand.grid(
  visit_year = seq(min(df[[time_var]], na.rm = TRUE),
                   max(df[[time_var]], na.rm = TRUE), length.out = 30),
  group_levels = unique(df[[group_var]])
)
names(pred_new)[2] <- group_var

# 协变量设为均值/众数
for (cv in covariates) {
  if (is.numeric(df[[cv]])) {
    pred_new[[cv]] <- mean(df[[cv]], na.rm = TRUE)
  } else {
    pred_new[[cv]] <- names(sort(table(df[[cv]]), decreasing = TRUE))[1]
  }
}

# 预测
pred_new$y_pred <- predict(model_rs, newdata = pred_new, re.form = ~0)

# ── 轨迹图 ──
  p_traj <- ggplot(pred_new, aes(x = visit_year, y = y_pred,
                                 color = .data[[group_var]],
                                 fill = .data[[group_var]])) +
    geom_line(linewidth = 0.8) +
    geom_ribbon(aes(ymin = y_pred - 1.96 * se, ymax = y_pred + 1.96 * se),
                alpha = 0.2, color = NA) +
    scale_color_manual(values = journal_colors(2)) +
    scale_fill_manual(values = journal_colors(2)) +
    labs(title = paste0("Longitudinal Trajectory: ", y_var, " by ", group_var))

  save_fig(p_traj, "03_results/figures/longitudinal_trajectory.pdf",
           width = "single", aspect = 4/3)
cat("\n  ✅ 已保存: 03_results/figures/longitudinal_trajectory.pdf\n")

# ── 结果汇总 ──
cat(sprintf("\n📋 纵向分析完成\n"))
cat(sprintf("  结局: %s\n", y_var))
cat(sprintf("  时间: %s\n", time_var))
cat(sprintf("  分组: %s\n", group_var))
cat(sprintf("  参与者: %d\n", n_distinct(df[[subject_id]])))
cat(sprintf("  总观测: %d\n", nrow(df)))
cat(sprintf("  时间×分组交互 P: %.4f\n", interaction_p))
