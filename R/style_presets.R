# style_presets.R
# 三种回归表格风格预设。主要差异包括：标准误括号、是否显示常数项、统计量顺序。

get_style_preset <- function(style = "default") {
  style <- match.arg(style, choices = c("default", "ajps", "asr"))

  star_levels <- c("*" = 0.10, "**" = 0.05, "***" = 0.01)

  presets <- list(
    default = list(
      name = "default",
      se_left = "(",
      se_right = ")",
      show_intercept = TRUE,
      stars = star_levels,
      gof_order = c("nobs", "r.squared", "adj.r.squared", "statistic", "AIC", "BIC"),
      gof_clean = c("N", "R²", "Adjusted R²", "F statistic", "AIC", "BIC"),
      gof_fmt = c(0, 3, 3, 3, 1, 1),
      note = "括号内为标准误；* p<0.1, ** p<0.05, *** p<0.01。"
    ),
    ajps = list(
      name = "ajps",
      se_left = "(",
      se_right = ")",
      show_intercept = FALSE,
      stars = star_levels,
      gof_order = c("nobs", "r.squared", "adj.r.squared", "statistic"),
      gof_clean = c("N", "R²", "Adjusted R²", "F statistic"),
      gof_fmt = c(0, 3, 3, 3),
      note = "AJPS 风格：默认不显示常数项；括号内为标准误；* p<0.1, ** p<0.05, *** p<0.01。"
    ),
    asr = list(
      name = "asr",
      se_left = "[",
      se_right = "]",
      show_intercept = TRUE,
      stars = star_levels,
      gof_order = c("nobs", "r.squared", "adj.r.squared", "AIC", "BIC", "statistic"),
      gof_clean = c("N", "R²", "Adjusted R²", "AIC", "BIC", "F statistic"),
      gof_fmt = c(0, 3, 3, 1, 1, 3),
      note = "ASR 风格：方括号内为标准误；* p<0.1, ** p<0.05, *** p<0.01。"
    )
  )

  presets[[style]]
}

build_gof_map <- function(style_preset) {
  data.frame(
    raw = style_preset$gof_order,
    clean = style_preset$gof_clean,
    fmt = style_preset$gof_fmt,
    stringsAsFactors = FALSE
  )
}

build_table_notes <- function(style_preset, robust_se = TRUE, notes = NULL) {
  se_note <- if (isTRUE(robust_se)) {
    "标准误采用 HC1 异方差稳健标准误。"
  } else {
    "标准误为模型默认标准误。"
  }

  c(style_preset$note, se_note, notes)
}

# 三线表外观设置 --------------------------------------------------------------
# 这一部分专门控制输出表格的中文字体、英文字体、字号、对齐方式等。
# 用户可以在 reg_report(table_theme = reg_table_theme(...)) 中自定义。
reg_table_theme <- function(
  chinese_font = "Microsoft YaHei",
  english_font = "Times New Roman",
  font_size = 10,
  note_size = 9,
  table_align = "center",
  variable_align = "left",
  bold_header = TRUE
) {
  list(
    chinese_font = chinese_font,
    english_font = english_font,
    font_size = font_size,
    note_size = note_size,
    table_align = table_align,
    variable_align = variable_align,
    bold_header = bold_header
  )
}

validate_table_theme <- function(table_theme) {
  needed <- c(
    "chinese_font", "english_font", "font_size", "note_size",
    "table_align", "variable_align", "bold_header"
  )

  if (!is.list(table_theme) || !all(needed %in% names(table_theme))) {
    stop(
      "`table_theme` 请使用 reg_table_theme() 生成，例如：\n",
      "reg_table_theme(chinese_font = '宋体', english_font = 'Times New Roman', font_size = 10)",
      call. = FALSE
    )
  }

  invisible(TRUE)
}

apply_reg_table_theme <- function(tbl, table_theme) {
  validate_table_theme(table_theme)

  # theme_booktabs() 会生成接近社科论文“三线表”的横线效果。
  tbl <- flextable::theme_booktabs(tbl)

  # fontname 控制英文和数字；eastasia.family 控制中文等东亚字符。
  tbl <- flextable::font(
    tbl,
    fontname = table_theme$english_font,
    cs.family = table_theme$english_font,
    hansi.family = table_theme$english_font,
    eastasia.family = table_theme$chinese_font,
    part = "all"
  )

  tbl <- flextable::fontsize(tbl, size = table_theme$font_size, part = "all")
  tbl <- flextable::fontsize(tbl, size = table_theme$note_size, part = "footer")
  tbl <- flextable::align(tbl, align = table_theme$table_align, part = "all")
  tbl <- flextable::align(tbl, j = 1, align = table_theme$variable_align, part = "body")

  if (isTRUE(table_theme$bold_header)) {
    tbl <- flextable::bold(tbl, part = "header")
  }

  flextable::autofit(tbl)
}
