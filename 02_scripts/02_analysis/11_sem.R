# ============================================================
# 结构方程模型 (SEM) — 路径分析 + 潜在变量模型
# ============================================================
# 适用场景：
#   路径分析：检验变量间的直接/间接效应（如 A→B→C）
#   验证性因子分析 (CFA)：验证量表/问卷的结构效度
#   潜在变量模型：测量不可直接观测的构念（如"社会经济地位"）
#   交叉滞后面板模型 (CLPM)：纵向数据中的双向因果
#
# 案例 1（路径分析）：生活方式 → BMI → 脑体积 → 认知
#   diet → BMI → brain_vol → cognition
#   同时估计所有路径系数
#
# 案例 2（CLPM 交叉滞后）：ABCD 纵向数据
#   wave1 脑影像 → wave2 认知
#   wave1 认知 → wave2 脑影像
#   检验双向因果方向
#
# 依赖: lavaan, semPlot
# ============================================================

library(tidyverse)
library(lavaan)
library(semPlot)
source("02_scripts/00_setup/01_theme_config.R")

df <- readRDS("01_data/processed/data_clean.rds")
cat("📊 样本:", nrow(df), "\n")

# ── 模型 1: 路径分析 — 中介路径模型 ──
cat("\n═══ 路径分析: 生活方式 → BMI → 脑体积 → 认知 ═══\n\n")

model_path <- '
  # 回归路径
  bmi ~ a * diet_score + age + sex
  brain_vol ~ b * bmi + age + sex
  cognition ~ c * brain_vol + d * bmi + age + sex

  # 间接效应
  indirect_diet := a * b * c
  indirect_bmi  := d * c
  total         := indirect_diet + d * b
'

fit_path <- sem(model_path, data = df)
summary(fit_path, fit.measures = TRUE, standardized = TRUE)

# 模型拟合度
fit_measures <- fitMeasures(fit_path, c("chisq", "df", "pvalue", "cfi", "tli",
                                         "rmsea", "rmsea.ci.lower",
                                         "rmsea.ci.upper", "srmr"))
cat("\n📋 模型拟合度:\n")
print(round(fit_measures, 3))

# ── 路径图 ──
pdf("03_results/figures/sem_path_diagram.pdf", width = 89/25.4, height = 89/25.4,
    fonts = "Helvetica", family = "Helvetica")
semPaths(fit_path, whatLabels = "std", layout = "tree",
         edge.label.cex = 0.6, sizeMan = 6, sizeLat = 8,
         edge.color = "black", color = list(
           man = "#E8F4FD", lat = "#FDE8E8"),
         mar = c(2, 2, 2, 2))
dev.off()
cat("  🖼️  已保存: 03_results/figures/sem_path_diagram.pdf (89 × 89 mm)\n")

# ── 模型 2: 验证性因子分析 (CFA) — 潜变量测量模型 ──
cat("\n═══ 验证性因子分析 (CFA) ═══\n\n")

model_cfa <- '
  # 潜在变量定义
  SES =~ income + education + occupation
  Health =~ bmi + blood_pressure + cholesterol
  Cognition =~ memory_score + executive_func + processing_speed
'

fit_cfa <- cfa(model_cfa, data = df)
summary(fit_cfa, fit.measures = TRUE, standardized = TRUE)

# CFA 拟合度
cat("\n📋 CFA 拟合度:\n")
cfi <- fitMeasures(fit_cfa, "cfi")
rmsea <- fitMeasures(fit_cfa, "rmsea")
cat(sprintf("  CFI = %.3f, RMSEA = %.3f\n", cfi, rmsea))

# ── 模型 3: 交叉滞后面板模型 (CLPM) — ABCD 纵向数据 ──
cat("\n═══ 交叉滞后面板模型 (CLPM) ═══\n\n")
cat("  📌 需要长格式数据转宽格式，确保有 wave1~wave4 变量\n")
cat("  例如: brain_w1, brain_w2, cog_w1, cog_w2\n\n")

# 检查是否有纵向变量
has_longitudinal <- all(c("brain_w1", "brain_w2", "cog_w1", "cog_w2") %in% names(df))

if (has_longitudinal) {
  model_clpm <- '
    # 自回归路径（稳定性）
    brain_w2 ~ a * brain_w1
    cog_w2 ~ b * cog_w1

    # 交叉滞后路径（双向因果）
    cog_w2 ~ c * brain_w1
    brain_w2 ~ d * cog_w1

    # 波内相关
    brain_w1 ~~ cog_w1
    brain_w2 ~~ cog_w2

    # 间接效应
    indirect_brain_to_cog := a * c
    indirect_cog_to_brain := b * d
  '

  fit_clpm <- sem(model_clpm, data = df)
  summary(fit_clpm, fit.measures = TRUE, standardized = TRUE)
  cat("  ✅ CLPM 完成\n")
} else {
  cat("  ⏭️  缺少纵向变量（brain_w1/w2, cog_w1/w2），跳过 CLPM\n")
  cat("  提示：使用 07_longitudinal.R 的 reshape 步骤先转宽格式\n")
}

# ── 结果汇总 ──
cat(sprintf("\n📋 SEM 分析完成\n"))
cat(sprintf("  路径分析 CFI = %.3f, RMSEA = %.3f\n",
            fitMeasures(fit_path, "cfi"),
            fitMeasures(fit_path, "rmsea")))
cat(sprintf("  CFA CFI = %.3f, RMSEA = %.3f\n",
            fitMeasures(fit_cfa, "cfi"),
            fitMeasures(fit_cfa, "rmsea")))
