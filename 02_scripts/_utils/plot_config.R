# ============================================================
# 图表格式配置
# ============================================================
# 使用方式:
#   source("02_scripts/_utils/plot_config.R")
#   set_journal("nature")     # 切换配色+列宽（默认nature）
#   save_fig(p, "figure.pdf") # 替代 ggsave，自动缩放
#
# 切换期刊只影响: 配色、列宽、最大高度
# 字号统一: 正文7pt, 轴标签7pt, 标题8pt
# ============================================================

library(ggplot2)

# ── 统一字号（投稿前按目标期刊调整） ──
#   Nature/Science: 7pt (规范 5-7pt)
#   Lancet:         8pt (规范 7-9pt)
#   JAMA:           9pt (规范 8-10pt)
BASE_SIZE <- 7        # 正文（轴标题、分面标签）
AXIS_SIZE <- 7        # 轴刻度数字
LABEL_SIZE <- 8       # 图表标题

# ── 期刊参数（配色 + 列宽 + 行宽限制） ──
JOURNAL_SPECS <- list(
  nature = list(
    width_single = 89,     width_double = 183,  max_height = 170,
    line_min = 0.25,       line_max = 1,
    colors = c("#E64B35", "#4DBBD5", "#00A087", "#3C5488",
               "#F39B7F", "#8491B4", "#91D1C2", "#DC0000")
  ),
  science = list(
    width_single = 84,     width_double = 178,  max_height = 230,
    line_min = 0.5,        line_max = 1.5,
    colors = c("#0072B2", "#D55E00", "#009E73", "#CC79A7",
               "#F0E442", "#56B4E9", "#E69F00", "#000000")
  ),
  jama = list(
    width_single = 85,     width_double = 177,  max_height = 230,
    line_min = 0.5,        line_max = 1.5,
    colors = c("#374E55", "#DF8F44", "#00A1D5", "#B24745",
               "#79AF97", "#6A6599", "#80796B", "#8A9FA3")
  ),
  lancet = list(
    width_single = 80,     width_double = 168,  max_height = 200,
    line_min = 0.5,        line_max = 1,
    colors = c("#00468B", "#ED0000", "#42B540", "#0099B4",
               "#925E9F", "#FDAF91", "#AD002A", "#ADB6B6")
  )
)

# ── 当前活跃期刊 ──
.current_journal <- "nature"

#' 切换目标期刊（只影响配色和列宽，字号不变）
set_journal <- function(journal = "nature") {
  if (!journal %in% names(JOURNAL_SPECS)) {
    stop("未知期刊: ", journal, ". 支持: ", paste(names(JOURNAL_SPECS), collapse = ", "))
  }
  .current_journal <<- journal
  assign(".current_journal", journal, envir = .GlobalEnv)
  # 刷新主题配色
  theme_set(make_theme())
  cat("📐 已切换到", journal, "格式\n")
}

#' 获取当前期刊配置
get_journal <- function() {
  JOURNAL_SPECS[[.current_journal]]
}

#' 获取列宽（mm）
fig_width <- function(col = "single") {
  spec <- get_journal()
  if (col == "single") spec$width_single else spec$width_double
}

#' 构建主题（字号统一，配色随期刊变）
make_theme <- function() {
  spec <- get_journal()
  theme_classic(base_size = BASE_SIZE, base_family = "sans") +
    theme(
      plot.background    = element_rect(fill = "white", color = NA),
      panel.background   = element_rect(fill = "white", color = NA),
      plot.title         = element_text(size = LABEL_SIZE, face = "bold",
                                        hjust = 0, margin = margin(b = 4)),
      plot.margin        = margin(4, 4, 2, 2),

      axis.title         = element_text(size = BASE_SIZE),
      axis.text          = element_text(size = AXIS_SIZE, color = "black"),
      axis.line          = element_line(linewidth = spec$line_min),
      axis.ticks         = element_line(linewidth = spec$line_min),
      axis.ticks.length  = unit(1.5, "mm"),

      legend.title       = element_text(size = AXIS_SIZE),
      legend.text        = element_text(size = AXIS_SIZE),
      legend.key.size    = unit(3, "mm"),
      legend.spacing     = unit(1, "mm"),
      legend.position    = "right",

      strip.background   = element_rect(fill = "white", color = "black",
                                        linewidth = spec$line_min),
      strip.text         = element_text(size = BASE_SIZE, face = "bold"),

      panel.grid.major   = element_blank(),
      panel.grid.minor   = element_blank(),
      panel.border       = element_blank()
    )
}

#' 保存图表
#' @param plot     ggplot 对象
#' @param filename 文件名（推荐 .pdf）
#' @param width    "single" 或 "double"
#' @param aspect   宽高比（宽/高）
save_fig <- function(plot, filename,
                     width = c("single", "double"),
                     aspect = 4/3, ...) {
  spec <- get_journal()

  w_mm <- if (is.numeric(width)) width else fig_width(width)
  h_mm <- min(w_mm / aspect, spec$max_height)
  w_in <- w_mm / 25.4
  h_in <- h_mm / 25.4

  dir.create(dirname(filename), showWarnings = FALSE, recursive = TRUE)

  if (grepl("\\.pdf$", filename)) {
    ggsave(filename, plot, width = w_in, height = h_in,
           dpi = 300, device = cairo_pdf, ...)
  } else {
    ggsave(filename, plot, width = w_in, height = h_in, dpi = 300, ...)
  }

  cat(sprintf("  🖼️  已保存: %s (%.0f × %.0f mm, %s)\n",
              filename, w_mm, h_mm, .current_journal))
}

#' 获取当前期刊配色
journal_colors <- function(n = NULL) {
  cols <- get_journal()$colors
  if (!is.null(n)) cols <- cols[1:min(n, length(cols))]
  cols
}

# ── 初始化 ──
set_journal("nature")
theme_set(make_theme())
update_geom_defaults("point", list(size = 1.2))
update_geom_defaults("line", list(linewidth = 0.5))
update_geom_defaults("bar", list(fill = "#4DBBD5"))

cat("📐 plot_config.R 已加载（当前：", .current_journal, "）\n")
cat("   字号统一: 正文", BASE_SIZE, "pt / 轴标签", AXIS_SIZE, "pt / 标题", LABEL_SIZE, "pt\n")
cat("   切换: set_journal('science'/'jama'/'lancet')\n")
