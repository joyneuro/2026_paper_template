# ============================================================
# 通用工具函数库
# ============================================================

# ── 1. Excel 变量配置读取 ──
read_excel_config <- function(file, sheet = "Variables") {
  readxl::read_excel(file, sheet = sheet)
}

# ── 2. Value2NA 解析与转换 ──
parse_value2na <- function(code_str) {
  if (is.na(code_str) || trimws(code_str) == "") return(NULL)
  parts <- trimws(strsplit(code_str, ",")[[1]])
  conds <- list()
  for (p in parts) {
    if (grepl("^<(-?[0-9.]+)", p))     conds <- c(conds, list(list(type = "lt", value = as.numeric(gsub("^<", "", p)))))
    else if (grepl("^>(-?[0-9.]+)", p)) conds <- c(conds, list(list(type = "gt", value = as.numeric(gsub("^>", "", p)))))
    else {
      val <- suppressWarnings(as.numeric(p))
      if (!is.na(val)) conds <- c(conds, list(list(type = "eq", value = val)))
    }
  }
  if (length(conds) == 0) NULL else conds
}

apply_value2na <- function(x, rules) {
  if (is.null(rules)) return(x)
  mask <- rep(FALSE, length(x))
  for (r in rules) {
    mask <- mask | switch(r$type,
      eq = x == r$value,
      lt = x < r$value,
      gt = x > r$value,
      le = x <= r$value,
      ge = x >= r$value,
      FALSE
    )
  }
  mask[is.na(mask)] <- FALSE
  x[mask] <- NA
  x
}

# ── 3. 派生变量辅助函数 ──
cut_breaks <- function(x, breaks, labels, right = FALSE) {
  cut(x, breaks = breaks, labels = labels, right = right)
}

case_when_derived <- function(df, source_col, new_col, ..., ordered = FALSE) {
  library(dplyr)
  conditions <- list(...)
  df <- df %>% mutate(!!new_col := case_when(!!!conditions))
  if (ordered) df[[new_col]] <- factor(df[[new_col]], levels = unique(df[[new_col]]))
  df
}

# ── 4. 表格输出 ──
save_table <- function(df, filename, path = "03_results/tables") {
  dir.create(path, showWarnings = FALSE, recursive = TRUE)
  write.csv(df, file.path(path, filename), row.names = FALSE)
  clipr::write_clip(df)  # 复制到剪贴板，方便粘贴到论文
  cat("✅ 已保存:", file.path(path, filename), "\n")
}

# ── 5. 模型结果提取 ──
extract_lm <- function(model, digits = 3) {
  s <- summary(model)
  coef <- as.data.frame(s$coefficients)
  coef$variable <- rownames(coef)
  coef <- coef[, c("variable", "Estimate", "Std. Error", "Pr(>|t|)")]
  names(coef) <- c("variable", "beta", "se", "p")
  coef$beta <- round(coef$beta, digits)
  coef$se <- round(coef$se, digits)
  coef$sig <- ifelse(coef$p < 0.001, "***", ifelse(coef$p < 0.01, "**", ifelse(coef$p < 0.05, "*", "")))
  coef
}

extract_glm <- function(model, digits = 3) {
  s <- summary(model)
  coef <- as.data.frame(s$coefficients)
  coef$variable <- rownames(coef)
  coef <- coef[, c("variable", "Estimate", "Std. Error", "Pr(>|z|)")]
  names(coef) <- c("variable", "beta", "se", "p")
  coef$or <- round(exp(coef$beta), digits)
  coef$ci_low <- round(exp(coef$beta - 1.96 * coef$se), digits)
  coef$ci_high <- round(exp(coef$beta + 1.96 * coef$se), digits)
  coef$sig <- ifelse(coef$p < 0.001, "***", ifelse(coef$p < 0.01, "**", ifelse(coef$p < 0.05, "*", "")))
  coef
}

extract_cox <- function(model, digits = 3) {
  s <- summary(model)
  coef <- as.data.frame(s$coefficients)
  coef$variable <- rownames(coef)
  coef$hr <- round(coef$`exp(coef)`, digits)
  ci <- confint(model)
  coef$ci_low <- round(exp(ci[, 1]), digits)
  coef$ci_high <- round(exp(ci[, 2]), digits)
  coef$sig <- ifelse(coef$`Pr(>|z|)` < 0.001, "***",
              ifelse(coef$`Pr(>|z|)` < 0.01, "**",
              ifelse(coef$`Pr(>|z|)` < 0.05, "*", "")))
  coef[, c("variable", "hr", "ci_low", "ci_high", "Pr(>|z|)", "sig")]
}

# ── 6. 打印分析摘要 ──
print_model_summary <- function(results, title = "分析结果") {
  cat("\n", paste(rep("=", 60), collapse = ""), "\n")
  cat("  ", title, "\n")
  cat(paste(rep("-", 60), collapse = ""), "\n")
  print(results)
  cat(paste(rep("=", 60), collapse = ""), "\n\n")
}
