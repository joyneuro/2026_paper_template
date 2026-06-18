# ============================================================
# PCA / 因子分析
# ============================================================

library(tidyverse)
library(FactoMineR)
library(factoextra)
source("02_scripts/00_setup/01_theme_config.R")

df <- readRDS("01_data/processed/data_clean.rds")

# ── 配置 ──
pca_vars <- c("var1", "var2", "var3", "var4", "var5")

# ── PCA ──
pca_data <- df[, pca_vars] %>%
  select(where(is.numeric)) %>%
  na.omit()

pca <- PCA(pca_data, scale.unit = TRUE, graph = FALSE)

# 方差解释
var_exp <- get_eigenvalue(pca)
print(var_exp)

# 碎石图
p_scree <- fviz_eig(pca, addlabels = TRUE,
         main = "Scree Plot", xlab = "Principal Components")
save_fig(p_scree, "03_results/figures/pca_scree.pdf",
         width = "single", aspect = 4/3)

# 变量贡献
p_var <- fviz_pca_var(pca, col.var = "contrib",
             gradient.cols = c("#00AFBB", "#E7B800", "#FC4E07"),
             repel = TRUE)
save_fig(p_var, "03_results/figures/pca_variables.pdf",
         width = "single", aspect = 1)

# 保存主成分得分
pca_scores <- as.data.frame(pca$ind$coord)
pca_scores$original_id <- rownames(pca_data)
write.csv(pca_scores, "03_results/tables/pca_scores.csv", row.names = FALSE)

cat("✅ PCA 完成\n")
