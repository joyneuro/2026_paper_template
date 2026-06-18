# ============================================================
# 聚类分析 — k-means + 潜在类别分析 (LCA)
# ============================================================
# 适用场景：
#   多病共存模式分型（multimorbidity clustering）
#   人群亚型发现（如饮食模式、行为模式、衰老轨迹）
#   UKB: 多种慢性病共病模式识别
#   ABCD: 行为/认知发展轨迹亚型
#
# 案例：基于多种慢性病进行人群聚类
#   输入：高血压、糖尿病、心脏病、中风、癌症等二分类变量
#   输出：3~5 个疾病亚型（如"代谢型""心血管型""健康型"）
#
# 依赖: tidyverse, cluster, factoextra, poLCA
# ============================================================

library(tidyverse)
library(cluster)
library(factoextra)
source("02_scripts/00_setup/01_theme_config.R")

df <- readRDS("01_data/processed/data_clean.rds")

# ── 配置 ──
# 聚类变量（通常是二分类或连续变量，建议标准化）
cluster_vars <- c("diabetes", "hypertension", "heart_disease",
                  "stroke", "cancer", "arthritis")
n_clusters   <- 3:5                     # 尝试的聚类数范围
seed         <- 123

# ── 数据准备 ──
cluster_data <- df[, cluster_vars] %>%
  na.omit() %>%
  scale()  # 标准化

cat("📊 聚类样本:", nrow(cluster_data), "\n")

# ── 方法 1: k-means 聚类 ──
cat("\n═══ k-means 聚类 ═══\n\n")

# 确定最佳 k 值（肘部法 + 轮廓系数）
set.seed(seed)
wss <- sapply(2:8, function(k) {
  kmeans(cluster_data, centers = k, nstart = 25)$tot.withinss
})

# 肘部图
p_elbow <- ggplot(data.frame(k = 2:8, wss = wss), aes(x = k, y = wss)) +
  geom_point(size = 2, color = "#E64B35") +
  geom_line(linewidth = 0.5, color = "#374E55") +
  labs(title = "Elbow Method for Optimal k", x = "Number of Clusters", y = "Total WSS")
save_fig(p_elbow, "03_results/figures/clustering_elbow.pdf",
         width = "single", aspect = 4/3)

# 轮廓系数
sil_width <- sapply(2:8, function(k) {
  km <- kmeans(cluster_data, centers = k, nstart = 25)
  mean(silhouette(km$cluster, dist(cluster_data))[, 3])
})

p_sil <- ggplot(data.frame(k = 2:8, sil = sil_width), aes(x = k, y = sil)) +
  geom_point(size = 2, color = "#4DBBD5") +
  geom_line(linewidth = 0.5, color = "#374E55") +
  labs(title = "Silhouette Width", x = "k", y = "Avg Silhouette")
save_fig(p_sil, "03_results/figures/clustering_silhouette.pdf",
         width = "single", aspect = 4/3)

# 选择最佳 k
best_k <- n_clusters[1]
if (length(n_clusters) > 1) {
  avg_sil <- sapply(n_clusters, function(k) {
    km <- kmeans(cluster_data, centers = k, nstart = 25)
    mean(silhouette(km$cluster, dist(cluster_data))[, 3])
  })
  best_k <- n_clusters[which.max(avg_sil)]
  cat(sprintf("  🏆 最佳 k = %d (轮廓系数 = %.3f)\n", best_k, max(avg_sil)))
}

# 最终 k-means
set.seed(seed)
km_final <- kmeans(cluster_data, centers = best_k, nstart = 50)
cluster_assign <- km_final$cluster

# ── 聚类可视化（PCA 降维） ──
p_cluster <- fviz_cluster(km_final, data = cluster_data,
                          palette = journal_colors(), ellipse.type = "norm",
                          ggtheme = theme_classic()) +
  labs(title = paste0("k-means Clustering (k = ", best_k, ")"))
save_fig(p_cluster, "03_results/figures/clustering_kmeans.pdf",
         width = "single", aspect = 1)

# ── 聚类特征描述 ──
# 每个聚类的变量均值
cluster_profile <- as.data.frame(cluster_data) %>%
  mutate(cluster = factor(km_final$cluster)) %>%
  group_by(cluster) %>%
  summarise(across(everything(), ~ mean(.x, na.rm = TRUE))) %>%
  mutate(n = as.vector(table(km_final$cluster)))

print(cluster_profile)
write.csv(cluster_profile, "03_results/tables/cluster_profiles.csv", row.names = FALSE)

# ── 方法 2: 潜在类别分析 LCA（适用于二分类变量） ──
cat("\n═══ 潜在类别分析 (LCA) ═══\n\n")

# 检查是否全是二分类
is_binary <- all(apply(df[, cluster_vars], 2, function(x) {
  length(unique(na.omit(x))) <= 3
}))

if (is_binary && requireNamespace("poLCA", quietly = TRUE)) {
  library(poLCA)

  # 构建 LCA 公式（所有变量都是二分类）
  lca_formula <- as.formula(paste0(
    "cbind(", paste(cluster_vars, collapse = ", "), ") ~ 1"
  ))

  # 尝试不同类别数
  lca_results <- list()
  for (k in 2:min(5, length(cluster_vars))) {
    set.seed(seed)
    try({
      fit <- poLCA(lca_formula, data = df[, cluster_vars], nclass = k,
                   maxiter = 500, verbose = FALSE)
      lca_results[[as.character(k)]] <- data.frame(
        classes = k,
        BIC = fit$bic,
        AIC = fit$aic,
        entropy = 1 - sum(-fit$P * log(fit$P)) / log(k)
      )
    })
  }

  lca_compare <- bind_rows(lca_results)
  print(lca_compare)
  write.csv(lca_compare, "03_results/tables/lca_comparison.csv", row.names = FALSE)
  cat("  ✅ LCA 完成\n")
} else {
  cat("  ⏭️  变量不是二分类或 poLCA 未安装，跳过 LCA\n")
}

# ── 结果汇总 ──
cat(sprintf("\n📋 聚类分析完成\n"))
cat(sprintf("  方法: k-means (k=%d)\n", best_k))
cat(sprintf("  聚类变量: %d 个\n", length(cluster_vars)))
cat(sprintf("  样本: %d\n", nrow(cluster_data)))
cat(sprintf("  各聚类大小: %s\n", paste(table(km_final$cluster), collapse = ", ")))
