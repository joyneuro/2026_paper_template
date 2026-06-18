# ============================================================
# 机器学习
# ============================================================

library(tidyverse)
library(caret)

df <- readRDS("01_data/processed/data_clean.rds")

# ── 配置 ──
features <- c("age", "sex", "bmi", "smoking", "income")
target   <- "outcome_binary"

# ── 数据准备 ──
set.seed(123)
train_idx <- createDataPartition(df[[target]], p = 0.7, list = FALSE)
train <- df[train_idx, ]
test  <- df[-train_idx, ]

# ── 模型训练（多种方法对比） ──
methods <- c("glm", "rf", "xgbTree")
results <- list()

for (method in methods) {
  cat("训练:", method, "...\n")
  model <- train(
    as.formula(paste(target, "~", paste(features, collapse = " + "))),
    data = train,
    method = method,
    trControl = trainControl(method = "cv", number = 5, classProbs = TRUE),
    preProcess = c("center", "scale")
  )
  pred <- predict(model, newdata = test)
  cm <- confusionMatrix(pred, test[[target]])
  results[[method]] <- data.frame(
    method = method,
    accuracy = cm$overall["Accuracy"],
    kappa = cm$overall["Kappa"],
    sensitivity = cm$byClass["Sensitivity"],
    specificity = cm$byClass["Specificity"]
  )
}

results_ml <- bind_rows(results)
print(results_ml)
write.csv(results_ml, "03_results/tables/ml_comparison.csv", row.names = FALSE)
