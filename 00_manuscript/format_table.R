# ============================================================
# format_table.R — 三线表格式化工具 V1.0
# ============================================================
# 功能：将 Markdown 表格渲染为学术论文三线表（three-line table）
# 适用：Quarto 文档中的 R 代码块
#
# 使用方法：
#   1. 在 .qmd 文件顶部加载：source("format_table.R")
#   2. 在需要表格的位置调用：style_table("tables/table1.md")
#   3. 表格文件按标准 Markdown 表格格式编写即可
#
# 依赖包：flextable, dplyr, officer
#   如果未安装，运行：install.packages(c("flextable", "dplyr", "officer"))
#
# 支持的表格格式特征：
#   - 粗体行（用 ** 标记的行会被加粗，适合 section header）
#   - 数字自动保留2位小数
#   - "值 (下限, 上限)" 格式自动格式化
#   - 子类行自动缩进
#   - 脚注（以 > 开头的行）放在表下方
# ============================================================

library(flextable)
library(dplyr)
library(officer) # fp_border

# ── 辅助函数：读取 Markdown 表格文件 ──────────────────────────
# 输入：.md 文件路径
# 输出：list(data = 数据框, title = 标题, footnotes = 脚注)
read_md_table <- function(file) {
  lines <- readLines(file, warn = FALSE, encoding = "UTF-8")

  # 提取标题（表格前面不含 | 的非空行）
  table_start <- grep("\\|", lines)[1]
  title <- NULL
  if (!is.na(table_start) && table_start > 1) {
    prev_lines <- lines[1:(table_start - 1)]
    prev_lines <- prev_lines[nzchar(trimws(prev_lines))]
    prev_lines <- prev_lines[!grepl("^\\s*$", prev_lines)]
    if (length(prev_lines) > 0) {
      title <- trimws(prev_lines[length(prev_lines)])
      title <- gsub("\\*\\*|\\*", "", title) # 去掉 markdown 加粗标记
    }
  }

  # 提取脚注（表格后面以 > 开头的行）
  table_end <- tail(grep("\\|", lines), 1)
  footnotes <- character(0)
  if (!is.na(table_end) && table_end < length(lines)) {
    after_lines <- lines[(table_end + 1):length(lines)]
    fn_lines <- after_lines[grepl("^>", after_lines)]
    footnotes <- trimws(gsub("^>\\s*", "", fn_lines))
  }

  # 提取表格数据
  tbl_lines <- lines[grepl("\\|", lines)]
  tbl_lines <- tbl_lines[!grepl("^\\|\\s*[-]+\\s*\\|", tbl_lines)]

  df <- read.table(
    text = tbl_lines,
    header = TRUE,
    sep = "|",
    strip.white = TRUE,
    comment.char = "",
    check.names = FALSE,
    stringsAsFactors = FALSE
  )

  df <- df[, c(-1, -ncol(df)), drop = FALSE]

  names(df) <- trimws(names(df))
  for (i in seq_along(df)) {
    if (is.character(df[[i]])) {
      df[[i]] <- trimws(df[[i]])
    }
  }

  # 提取并清理加粗标记（*** 和 ** 都处理）
  first_col <- names(df)[1]
  attr(df, "bold_rows") <- grepl("\\*", df[[first_col]])
  df[[first_col]] <- gsub("\\*\\*\\*", "", df[[first_col]])
  df[[first_col]] <- gsub("\\*\\*", "", df[[first_col]])

  list(data = df, title = title, footnotes = footnotes)
}

# ── 数值格式化 ─────────────────────────────────────────
# 将表格中的数值统一保留指定位数小数
format_table_numbers <- function(df, dp = 2) {
  for (col in seq_along(df)) {
    if (!is.character(df[[col]])) {
      next
    }

    # ---- 减号标准化 ----
    # U+2212 (MINUS SIGN) = UTF-8 E2 88 92 → ASCII "-"
    minus_utf8 <- intToUtf8(0x2212)
    df[[col]] <- gsub(minus_utf8, "-", df[[col]], fixed = TRUE)

    # ---- 空格规范化 ----
    # 关键：先把 NBSP (U+00A0) 转为普通空格，否则 R 默认正则 \s 不匹配它
    nbsp <- intToUtf8(0x00A0)
    df[[col]] <- gsub(nbsp, " ", df[[col]], fixed = TRUE)

    # 处理 "(  ", "   )", ",   ", "( -" 等多余空格
    df[[col]] <- gsub("\\s+\\)", ")", df[[col]], perl = TRUE)
    df[[col]] <- gsub("\\(\\s+", "(", df[[col]], perl = TRUE)
    df[[col]] <- gsub(",\\s+", ", ", df[[col]], perl = TRUE)
    df[[col]] <- gsub("\\s{2,}", " ", df[[col]], perl = TRUE)
    df[[col]] <- gsub("\\(-", "(-", df[[col]])

    # ---- 模式 1: "值 (下限, 上限)" ----
    ci_pattern <- "^(-?[0-9]+\\.[0-9]+)\\s*\\((-?[0-9]+\\.[0-9]+),\\s*(-?[0-9]+\\.[0-9]+)\\)$"

    vals <- df[[col]][nzchar(df[[col]])]
    if (length(vals) == 0) {
      next
    }

    if (grepl(ci_pattern, vals[1])) {
      fmt <- paste0("%.", dp, "f")

      for (i in seq_along(df[[col]])) {
        x <- df[[col]][i]
        if (nzchar(x) && grepl(ci_pattern, x)) {
          p <- regmatches(x, regexec(ci_pattern, x))[[1]]
          x_num <- round(as.numeric(p[2]), dp)
          lo_num <- round(as.numeric(p[3]), dp)
          hi_num <- round(as.numeric(p[4]), dp)
          df[[col]][i] <- paste0(
            sprintf(fmt, x_num),
            " (",
            sprintf(fmt, lo_num),
            ", ",
            sprintf(fmt, hi_num),
            ")"
          )
        }
      }
      next
    }

    # ---- 模式 2: 纯数字 ----
    num_pattern <- "^(-?[0-9]+\\.[0-9]+)$"
    if (grepl(num_pattern, vals[1])) {
      fmt <- paste0("%.", dp, "f")
      for (i in seq_along(df[[col]])) {
        x <- df[[col]][i]
        if (nzchar(x) && grepl(num_pattern, x)) {
          df[[col]][i] <- sprintf(fmt, round(as.numeric(x), dp))
        }
      }
    }

    # ---- 模式 3: "~number" 如 ~3.0（兼容 Quarto 转义的 \~） ----
    tilde_pattern <- "^\\\\?~(-?[0-9]+\\.[0-9]+)$"
    if (grepl(tilde_pattern, vals[1])) {
      fmt <- paste0("%.", dp, "f")
      for (i in seq_along(df[[col]])) {
        x <- df[[col]][i]
        if (nzchar(x) && grepl(tilde_pattern, x)) {
          p <- regmatches(x, regexec(tilde_pattern, x))[[1]]
          df[[col]][i] <- paste0("~", sprintf(fmt, round(as.numeric(p[2]), dp)))
        }
      }
    }
  }

  df
}

# ── 基础构建 ──────────────────────────────────────────
# 创建 flextable 对象并设置字体、字号、对齐方式
build_base <- function(
  df,
  font_name = "Times New Roman",
  size_body = 9,
  size_header = 9,
  align_header = "center",
  align_body = "center",
  bold_header = TRUE
) {
  ft <- flextable(df) |>
    autofit() |>
    font(fontname = font_name, part = "all") |>
    fontsize(size = size_body, part = "body") |>
    fontsize(size = size_header, part = "header") |>
    align(align = align_header, part = "header")

  for (i in seq_along(df)) {
    if (is.numeric(df[[i]])) {
      ft <- ft |> align(j = i, align = "right", part = "body")
    } else {
      ft <- ft |> align(j = i, align = align_body, part = "body")
    }
  }

  if (bold_header) {
    ft <- ft |> bold(part = "header")
  }

  ft <- ft |> set_table_properties(layout = "autofit")
  ft
}

# ── 主入口 ────────────────────────────────────────────
# 输入：Markdown 表格文件路径
# 输出：flextable 对象（在 Quarto 中自动渲染）
style_table <- function(file, caption = NULL) {
  tbl <- read_md_table(file)
  df <- tbl$data

  # 数值格式化（强制 2 位小数，四舍五入）
  df <- format_table_numbers(df, dp = 2)

  # ── 1. 构建基础表格 ──
  result <- build_base(
    df,
    font_name = "Times New Roman",
    size_body = 9,
    size_header = 9,
    align_body = "left",
    bold_header = TRUE
  ) |>
    padding(padding = 3, part = "all")

  # ── 2. 添加标题（表格上方） ──
  cap <- caption
  if (is.null(cap) && !is.null(tbl$title)) {
    cap <- tbl$title
  }
  if (!is.null(cap)) {
    result <- result |>
      add_header_lines(values = cap, top = TRUE) |>
      fontsize(i = 1, part = "header", size = 9) |>
      bold(i = 1, part = "header")
  }

  # ── 3. 三线表边框 ──
  result <- result |> border_remove()

  if (!is.null(cap)) {
    # 有标题: header[1]=标题, header[2]=列名
    # 顶线 = hline after row1（标题与列名之间）
    # 中线 = hline after row2（列名与数据之间）
    result <- result |>
      hline(i = 1, part = "header", border = officer::fp_border(width = 1)) |>
      hline(
        i = 2,
        part = "header",
        border = officer::fp_border(width = 0.75)
      ) |>
      hline_bottom(border = officer::fp_border(width = 1))
  } else {
    # 无标题: header[1]=列名
    # 顶线 = hline_top
    # 中线 = hline after row1
    result <- result |>
      hline_top(border = officer::fp_border(width = 1)) |>
      hline(
        i = 1,
        part = "header",
        border = officer::fp_border(width = 0.75)
      ) |>
      hline_bottom(border = officer::fp_border(width = 1))
  }

  # ── 4. 加粗 section header 行 ──
  bold_rows <- attr(df, "bold_rows")
  if (any(bold_rows)) {
    result <- result |> bold(i = which(bold_rows), j = 1, part = "body")
  }

  # ── 5. 缩进子类行 ──
  if (!is.null(bold_rows)) {
    sub_rows <- which(!bold_rows)
    if (length(sub_rows) > 0) {
      result <- result |>
        padding(i = sub_rows, j = 1, padding.left = 12, part = "body")
    }
  }

  # ── 6. 添加脚注 ──
  if (length(tbl$footnotes) > 0) {
    fn_text <- paste(tbl$footnotes, collapse = " ")
    result <- result |>
      add_footer_lines(fn_text) |>
      font(fontname = "Times New Roman", part = "footer") |>
      fontsize(size = 8, part = "footer") |>
      italic(part = "footer")
  }

  result
}
