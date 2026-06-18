# ============================================================
# 描述性统计与 Table 1
# ============================================================

library(tidyverse)
library(tableone)

df <- readRDS("01_data/processed/data_clean.rds")

# ── 配置 ──
# 按你的变量修改以下列表
X_vars     <- c("age", "sex", "bmi", "smoking")
Y_vars     <- c("outcome_continuous", "outcome_binary")
strata_var <- "sex"  # 按什么变量分组

# ── Table 1 ──
all_vars <- c(X_vars, Y_vars)
tab1 <- CreateTableOne(
  vars = all_vars,
  strata = strata_var,
  data = df,
  factorVars = c("sex", "smoking"),
  test = TRUE,
  smd = TRUE
)

print(tab1, showAllLevels = TRUE, smd = TRUE)

# ── 保存 ──
tab1_csv <- print(tab1, showAllLevels = TRUE, smd = TRUE, quote = FALSE, noSpaces = TRUE)
write.csv(tab1_csv, "03_results/tables/table1_descriptive.csv")
cat("✅ 已保存: 03_results/tables/table1_descriptive.csv\n")
