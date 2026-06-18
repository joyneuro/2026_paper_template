# ============================================================
# 基础可视化
# ============================================================

library(tidyverse)
source("02_scripts/00_setup/01_theme_config.R")

df <- readRDS("01_data/processed/data_clean.rds")

# ── 配置 ──
x_vars <- c("age", "bmi")
y_vars <- c("Y_cont1", "Y_cont2")

# ── 分布图 ──
for (v in x_vars) {
  p <- ggplot(df, aes(x = .data[[v]])) +
    geom_histogram(fill = "#4DBBD5", color = "white", bins = 30) +
    labs(title = paste("Distribution of", v))
  save_fig(p, paste0("03_results/figures/dist_", v, ".pdf"),
           width = "single", aspect = 4/3)
}

# ── 分组箱线图 ──
for (y in y_vars) {
  for (g in c("sex", "age_group")) {
    if (!g %in% names(df)) next
    p <- ggplot(df, aes(x = factor(.data[[g]]), y = .data[[y]], fill = factor(.data[[g]]))) +
      geom_boxplot(outlier.shape = NA, alpha = 0.7) +
      geom_jitter(width = 0.2, size = 0.3, alpha = 0.3) +
      scale_fill_manual(values = journal_colors()) +
      labs(title = paste(y, "by", g)) +
      theme(legend.position = "none")
    save_fig(p, paste0("03_results/figures/boxplot_", y, "_by_", g, ".pdf"),
             width = "single", aspect = 4/3)
  }
}

# ── 散点图 + 回归线 ──
for (y in y_vars) {
  p <- ggplot(df, aes(x = .data[[x_vars[1]]], y = .data[[y]])) +
    geom_point(alpha = 0.3, size = 0.5) +
    geom_smooth(method = "lm", color = "#E64B35", se = TRUE, linewidth = 0.5) +
    labs(title = paste(y, "vs", x_vars[1]))
  save_fig(p, paste0("03_results/figures/scatter_", y, "_vs_", x_vars[1], ".pdf"),
           width = "single", aspect = 1)
}

cat("✅ 基础可视化完成\n")
