# reg_report.R
# 主函数：一键把多个 lm/glm 模型导出为社科论文常用回归表格，并可同时生成诊断图。

# 当用户在 RStudio 中运行 source("R/reg_report.R") 时，自动加载同目录脚本。
.reg2paper_this_file <- tryCatch(
  normalizePath(dirname(sys.frame(1)$ofile), mustWork = TRUE),
  error = function(e) normalizePath("R", mustWork = FALSE)
)

source(file.path(.reg2paper_this_file, "utils.R"), encoding = "UTF-8")
source(file.path(.reg2paper_this_file, "style_presets.R"), encoding = "UTF-8")
source(file.path(.reg2paper_this_file, "diagnostic_plot.R"), encoding = "UTF-8")

reg_report <- function(
  models,
  output_file = "regression_results.docx",
  style = "default",
  robust_se = TRUE,
  coef_map = NULL,
  model_names = NULL,
  title = "回归结果",
  notes = NULL,
  table_theme = reg_table_theme(),
  diagnostic = TRUE,
  diagnostic_file = "diagnostic_plots.png"
) {
  message("正在检查依赖包和输入模型 ...")
  check_required_packages()

  models <- normalize_models(models)
  validate_models(models)
  model_names <- check_model_names(models, model_names)
  names(models) <- model_names

  output_file <- check_output_file(output_file)
  output_ext <- tolower(tools::file_ext(output_file))

  style_preset <- get_style_preset(style)
  validate_table_theme(table_theme)
  gof_map <- build_gof_map(style_preset)
  table_notes <- build_table_notes(style_preset, robust_se, notes)

  message("正在计算标准误并整理变量名称 ...")
  vcov_arg <- make_vcov_list(models, robust_se = robust_se)
  statistic_fmt <- paste0(style_preset$se_left, "{std.error}", style_preset$se_right)
  complete_coef_map <- build_complete_coef_map(
    models = models,
    coef_map = coef_map,
    show_intercept = style_preset$show_intercept
  )

  message("正在生成回归表格 ...")
  tbl <- modelsummary::modelsummary(
    models,
    output = "flextable",
    estimate = "{estimate}{stars}",
    statistic = statistic_fmt,
    stars = style_preset$stars,
    vcov = vcov_arg,
    coef_map = complete_coef_map,
    gof_map = gof_map,
    fmt = 3,
    notes = table_notes
  )

  # 使用 flextable 的 booktabs 风格生成接近“三线表”的效果。
  tbl <- flextable::set_caption(tbl, caption = title)
  tbl <- apply_reg_table_theme(tbl, table_theme)

  if (output_ext == "docx") {
    flextable::save_as_docx(tbl, path = output_file)
  } else if (output_ext == "html") {
    flextable::save_as_html(tbl, path = output_file)
  }

  message("回归表格已保存：", output_file)

  if (isTRUE(diagnostic)) {
    diagnostic_plot(
      models = models,
      diagnostic_file = diagnostic_file,
      model_names = model_names
    )
  }

  invisible(list(
    table = tbl,
    output_file = output_file,
    diagnostic_file = if (isTRUE(diagnostic)) diagnostic_file else NULL,
    style = style
  ))
}
