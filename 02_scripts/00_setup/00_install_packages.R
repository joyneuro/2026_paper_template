# ============================================================
# 安装依赖包（首次运行）
# ============================================================
required <- c(
  # 数据处理
  "tidyverse", "readxl", "openxlsx",
  # 描述性统计
  "tableone", "Hmisc",
  # 回归 + 生存分析
  "survival", "survminer", "rms",
  # 纵向混合模型
  "lme4", "lmerTest",
  # 中介 + 结构方程模型
  "mediation", "lavaan", "semPlot",
  # 聚类分析
  "cluster", "factoextra", "poLCA",
  # 因果推断
  "MatchIt", "WeightIt", "cobalt", "survey",
  # 典型相关
  "yacca", "CCA", "ggrepel",
  # 机器学习
  "caret", "glmnet",
  # PCA/因子分析
  "FactoMineR", "factoextra",
  # 可视化
  "forestplot", "gridExtra", "corrplot",
  # 报告 + 工具
  "knitr", "rmarkdown", "here", "clipr"
)

install_if_missing <- function(pkg) {
  if (!require(pkg, character.only = TRUE)) {
    install.packages(pkg, repos = "https://cloud.r-project.org")
    library(pkg, character.only = TRUE)
  }
}

invisible(lapply(required, install_if_missing))
cat("✅ 所有依赖包已就绪\n")
