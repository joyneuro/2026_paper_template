# ============================================================
# 因果推断 — 倾向性评分匹配 (PSM) + 逆概率加权 (IPTW)
# ============================================================
# 适用场景：
#   观察性研究中模拟随机化，减少混杂偏倚
#   比较"暴露组 vs 对照组"的因果效应
#
# 案例 1（PSM）：高 BMI（≥30）vs 正常 BMI 对糖尿病风险的影响
#   暴露 = bmi_cat（二分类），结局 = diabetes
#   → 匹配年龄、性别、吸烟等协变量
#
# 案例 2（IPTW）：健康饮食模式 vs 不健康饮食对心血管事件的影响
#   暴露 = diet_score（二分类），结局 = CVD
#   → 加权后两组协变量均衡，直接比较结局
#
# 依赖: MatchIt, WeightIt, cobalt, survey
# ============================================================

library(tidyverse)
library(MatchIt)
library(WeightIt)
library(cobalt)
library(survey)
source("02_scripts/00_setup/01_theme_config.R")

df <- readRDS("01_data/processed/data_clean.rds")

# ── 配置 ──
treat_var   <- "exposure_binary"      # 处理/暴露变量（0/1 二分类）
outcome_var <- "outcome_continuous"    # 结局变量
covariates  <- c("age", "sex", "smoking", "income", "education")

# ── 方法 1: PSM 倾向性评分匹配 ──
cat("═══ 倾向性评分匹配 (PSM) ═══\n\n")

formula_ps <- as.formula(paste(treat_var, "~",
                                paste(covariates, collapse = " + ")))

# 1:1 最近邻匹配
psm <- matchit(formula_ps, data = df,
               method = "nearest", ratio = 1,
               caliper = 0.2, distance = "glm")

# 匹配前后均衡性检验
summary(psm)
love.plot(psm, binary = "std", thresholds = c(m = 0.1),
          title = "Covariate Balance: Before vs After Matching")
save_fig(last_plot(), "03_results/figures/psm_balance.pdf",
         width = "double", aspect = 4/3)

# 匹配后数据
df_matched <- match.data(psm)
cat(sprintf("\n  ✅ 匹配完成: %d 处理组 + %d 对照组\n",
            sum(df_matched[[treat_var]] == 1),
            sum(df_matched[[treat_var]] == 0)))

# 匹配后效应估计
if (is.numeric(df_matched[[outcome_var]])) {
  # 连续结局
  model_psm <- lm(as.formula(paste(outcome_var, "~", treat_var)),
                  data = df_matched, weights = weights)
  cat("\n  PSM 效应估计（连续结局）:\n")
  print(summary(model_psm)$coefficients[treat_var, ])
} else {
  # 二分类结局
  model_psm <- glm(as.formula(paste(outcome_var, "~", treat_var)),
                   data = df_matched, weights = weights, family = binomial())
  cat(sprintf("\n  PSM 效应估计（OR = %.3f, 95%% CI: %.3f-%.3f)\n",
              exp(coef(model_psm)[treat_var]),
              exp(confint(model_psm)[treat_var, 1]),
              exp(confint(model_psm)[treat_var, 2])))
}

# ── 方法 2: IPTW 逆概率加权 ──
cat("\n═══ 逆概率加权 (IPTW) ═══\n\n")

# 计算权重（稳定权重的倾向性评分）
weight_fit <- weightit(formula_ps, data = df,
                       method = "ps", stabilize = TRUE)

# 加权后均衡性
summary(weight_fit)
love.plot(weight_fit, binary = "std", thresholds = c(m = 0.1),
          title = "Covariate Balance: IPTW Weights")
save_fig(last_plot(), "03_results/figures/iptw_balance.pdf",
         width = "double", aspect = 4/3)

# 加权后效应估计（使用 survey 包获取正确标准误）
df$iptw_weights <- weight_fit$weights
design <- svydesign(ids = ~1, weights = ~iptw_weights, data = df)

if (is.numeric(df[[outcome_var]])) {
  model_iptw <- svyglm(as.formula(paste(outcome_var, "~", treat_var)),
                        design = design)
  cat("\n  IPTW 效应估计（连续结局）:\n")
  print(summary(model_iptw)$coefficients[treat_var, ])
} else {
  model_iptw <- svyglm(as.formula(paste(outcome_var, "~", treat_var)),
                        design = design, family = quasibinomial())
  cat(sprintf("\n  IPTW 效应估计（OR = %.3f, 95%% CI: %.3f-%.3f)\n",
              exp(coef(model_iptw)[treat_var]),
              exp(confint(model_iptw)[treat_var, 1]),
              exp(confint(model_iptw)[treat_var, 2])))
}

# ── 结果汇总 ──
cat(sprintf("\n📋 因果推断分析完成\n"))
cat(sprintf("  处理变量: %s\n", treat_var))
cat(sprintf("  结局变量: %s\n", outcome_var))
cat(sprintf("  协变量: %d 个\n", length(covariates)))
cat(sprintf("  总样本: %d\n", nrow(df)))
cat(sprintf("  处理组: %d (%d%%)\n",
            sum(df[[treat_var]] == 1),
            round(mean(df[[treat_var]] == 1) * 100)))
