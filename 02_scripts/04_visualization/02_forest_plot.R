# ============================================================
# 森林图（适用于回归/生存/分层分析结果）
# ============================================================

library(tidyverse)
library(forestplot)
source("02_scripts/00_setup/01_theme_config.R")

# ── 示例数据（替换为你的分析结果） ──
results <- read.csv("03_results/tables/regression_linear.csv")
# 或: results <- read.csv("03_results/tables/subgroup_analysis.csv")
# 或: results <- read.csv("03_results/tables/survival_cox.csv")

# ── 森林图（基于 subgroup 分析结果示例） ──
if ("stratify_level" %in% names(results)) {
  plot_data <- results %>%
    filter(variable == "X1") %>%  # 只显示暴露变量
    mutate(
      label = stratify_level,
      mean = Estimate,
      low = Estimate - 1.96 * se,
      high = Estimate + 1.96 * se
    )

  p <- ggplot(plot_data, aes(x = mean, y = reorder(label, mean))) +
    geom_vline(xintercept = 0, linetype = "dashed", color = "gray50") +
    geom_point(size = 2.5, color = "#374E55") +
    geom_errorbarh(aes(xmin = low, xmax = high), height = 0.15, color = "#374E55") +
    labs(title = "Forest Plot: Subgroup Analysis",
         x = "Estimate (95% CI)", y = "")

  save_fig(p, "03_results/figures/forest_plot.pdf",
           width = "double", aspect = 1.5)
  cat("✅ 森林图已保存\n")
}
