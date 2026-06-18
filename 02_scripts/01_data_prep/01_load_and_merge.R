# ============================================================
# 数据加载与合并
# ============================================================
# 修改 DATA_PATH 指向你的实际数据文件

library(tidyverse)
source("02_scripts/_utils/functions.R")

# ── 配置 ──
DATA_PATH <- "01_data/raw/your_data.rds"      # <- 修改为你的数据路径
CONFIG_PATH <- "01_data/variable_descriptions.xlsx"  # <- 变量描述文件

# ── 加载原始数据 ──
df <- readRDS(DATA_PATH)
cat("📂 已加载数据:", nrow(df), "行 x", ncol(df), "列\n")

# ── 读取变量配置 ──
config <- read_excel_config(CONFIG_PATH)
cat("📋 变量配置:", nrow(config), "个变量\n")

# ── 应用 Value2NA（如果配置中有） ──
if ("Value2NA" %in% names(config) && "Variable_name" %in% names(config)) {
  for (i in seq_len(nrow(config))) {
    v <- config$Variable_name[i]
    code <- config$Value2NA[i]
    if (!is.na(code) && code != "" && v %in% names(df)) {
      rules <- parse_value2na(code)
      if (!is.null(rules)) {
        df[[v]] <- apply_value2na(df[[v]], rules)
        cat("  🔧", v, "Value2NA:", code, "\n")
      }
    }
  }
}

# ── 保存清洗后数据 ──
saveRDS(df, "01_data/processed/data_clean.rds")
cat("✅ 已保存: 01_data/processed/data_clean.rds\n")
