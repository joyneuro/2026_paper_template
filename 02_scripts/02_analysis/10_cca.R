# ============================================================
# 典型相关分析 (CCA) — 两组变量间的多变量关联
# ============================================================
# 适用场景：
#   脑-行为关联：一组脑影像变量 vs 一组行为/认知变量
#   暴露-结局系统：一组饮食变量 vs 一组代谢变量
#   多变量降维：找出两组变量间的共享潜在维度
#
# 案例：脑影像指标（皮质厚度×各区）与认知表现（多个认知测试）的关联
#   X 组：多个脑区皮质厚度
#   Y 组：多个认知测试得分
#   → CCA 找出"脑-认知"共享维度
#
# 依赖: CCA, yacca, ggplot2
# ============================================================

library(tidyverse)
library(ggrepel)
source("02_scripts/00_setup/01_theme_config.R")

# ── 配置 ──
# X 组变量（如脑影像指标）
x_vars <- c("brain_vol_L", "brain_vol_R", "cortical_thick",
            "subcortical_vol", "white_matter_vol")
# Y 组变量（如行为/认知指标）
y_vars <- c("cognitive_score", "memory_score", "executive_func",
            "processing_speed")

# 检查是否需要正则化（变量多时建议）
regularized <- ifelse(length(x_vars) + length(y_vars) > 20, TRUE, FALSE)

df <- readRDS("01_data/processed/data_clean.rds")

# ── 数据准备 ──
cca_data <- df[, c(x_vars, y_vars)] %>% na.omit()
cat("📊 CCA 样本:", nrow(cca_data), "\n")

x_matrix <- as.matrix(cca_data[, x_vars])
y_matrix <- as.matrix(cca_data[, y_vars])

# ── CCA 分析 ──
library(yacca)

# 标准 CCA
cca_fit <- cca(x_matrix, y_matrix)

# 输出结果
cat("\n═══ CCA 结果 ═══\n\n")
cat(sprintf("  典型维度数: %d\n", cca_fit$ncan))
cat(sprintf("\n  典型相关系数:\n"))
for (i in 1:min(3, cca_fit$ncan)) {
  cat(sprintf("    CV%d: r = %.4f (P = %.4f)\n",
              i, cca_fit$cor[i], cca_fit$p[i]))
}

# 维度显著性检验
cat("\n  维度显著性:\n")
print(cca_fit$p[1:min(3, length(cca_fit$p))])

# ── 载荷可视化 ──
# 前两个典型变量的载荷
if (cca_fit$ncan >= 2) {
  # X 组载荷
  x_loadings <- data.frame(
    variable = x_vars,
    CV1 = cca_fit$xcanload[, 1],
    CV2 = cca_fit$xcanload[, 2],
    group = "Brain (X)"
  )

  # Y 组载荷
  y_loadings <- data.frame(
    variable = y_vars,
    CV1 = cca_fit$ycanload[, 1],
    CV2 = cca_fit$ycanload[, 2],
    group = "Behavior (Y)"
  )

  loadings_df <- bind_rows(x_loadings, y_loadings)

  # 载荷图
  p_cca <- ggplot(loadings_df, aes(x = CV1, y = CV2, label = variable)) +
    geom_hline(yintercept = 0, linetype = "dashed", color = "gray70") +
    geom_vline(xintercept = 0, linetype = "dashed", color = "gray70") +
    geom_point(aes(color = group), size = 2) +
    geom_text_repel(aes(color = group), size = 2.5, max.overlaps = 20) +
    scale_color_manual(values = journal_colors(2)) +
    labs(title = "CCA Loadings",
         x = paste0("Canonical Variate 1 (r = ", round(cca_fit$cor[1], 3), ")"),
         y = paste0("Canonical Variate 2 (r = ", round(cca_fit$cor[2], 3), ")"))

  save_fig(p_cca, "03_results/figures/cca_loadings.pdf",
           width = "single", aspect = 1)
  cat("\n  ✅ 已保存: 03_results/figures/cca_loadings.pdf\n")
}

# ── 正则化 CCA (RCCA) — 变量多时推荐 ──
if (regularized && requireNamespace("CCA", quietly = TRUE)) {
  library(CCA)

  cat("\n═══ 正则化 CCA (RCCA) ═══\n\n")

  # 交叉验证选择正则化参数
  rcca_fit <- CCA::rcc(x_matrix, y_matrix, ncomps = min(3, ncol(x_matrix)),
                        lambda1 = 0.1, lambda2 = 0.1)

  cat("  RCCA 完成（λ1 = 0.1, λ2 = 0.1）\n")
}

# ── 结果汇总 ──
cat(sprintf("\n📋 CCA 分析完成\n"))
cat(sprintf("  X 组变量: %d 个 (%s)\n", length(x_vars),
            paste(x_vars[1:min(3, length(x_vars))], collapse = ", ")))
cat(sprintf("  Y 组变量: %d 个 (%s)\n", length(y_vars),
            paste(y_vars[1:min(3, length(y_vars))], collapse = ", ")))
cat(sprintf("  样本量: %d\n", nrow(cca_data)))

rm(x_matrix, y_matrix, cca_data)
