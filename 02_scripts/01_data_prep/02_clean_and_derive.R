# ============================================================
# 数据清洗与派生变量
# ============================================================
# 在这里定义你的派生变量生成代码

library(tidyverse)
library(dplyr)

df <- readRDS("01_data/processed/data_clean.rds")
cat("📂 已加载数据:", nrow(df), "行 x", ncol(df), "列\n")

# ── 派生变量示例 ──
# 修改为你需要的派生变量

# 连续变量分段
# df$bmi_cat <- cut(df$bmi, breaks = c(0, 18.5, 25, 30, Inf),
#                   labels = c("<18.5", "18.5-25", "25-30", ">=30"))

# 分类合并
# df$smk_ever <- ifelse(df$smoking %in% c(1, 2), 1, 0)

# 数值计算
# df$waist_hip <- df$waist / df$hip

# 年龄分组
# df$age_group <- cut(df$age, breaks = c(0, 50, 60, 70, Inf),
#                     labels = c("<50", "50-59", "60-69", ">=70"))

cat("✅ 派生变量处理完成\n")

# ── 保存 ──
saveRDS(df, "01_data/processed/data_clean.rds")
cat("✅ 已保存: 01_data/processed/data_clean.rds\n")
