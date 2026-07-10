# diagnostic_plot.R
# 使用 performance + see 为 lm/glm 模型生成论文写作中常见的诊断图。

diagnostic_plot <- function(
  models,
  diagnostic_file = "diagnostic_plots.png",
  model_names = NULL,
  width = NULL,
  height = NULL,
  dpi = 300
) {
  check_required_packages()

  models <- normalize_models(models)
  validate_models(models)
  model_names <- check_model_names(models, model_names)
  diagnostic_file <- check_image_file(diagnostic_file)

  message("正在生成模型诊断图 ...")

  one_plot <- function(model, model_name) {
    # performance::check_model() 会计算残差、QQ、同方差性、杠杆值等诊断信息；
    # see 包负责把这些诊断信息画成适合论文检查的图形。
    checked <- performance::check_model(model, panel = TRUE)
    plotted <- plot(checked)

    if (inherits(plotted, "list")) {
      plotted <- patchwork::wrap_plots(plotted, ncol = 2)
    }

    plotted + patchwork::plot_annotation(title = model_name)
  }

  plots <- purrr::map2(models, model_names, one_plot)

  combined_plot <- if (length(plots) == 1) {
    plots[[1]]
  } else {
    patchwork::wrap_plots(plots, ncol = 1)
  }

  width <- width %||% 9
  height <- height %||% max(7, 5.5 * length(plots))

  ggplot2::ggsave(
    filename = diagnostic_file,
    plot = combined_plot,
    width = width,
    height = height,
    dpi = dpi,
    limitsize = FALSE
  )

  message("诊断图已保存：", diagnostic_file)
  invisible(combined_plot)
}

# 一个很小的空值辅助函数，避免额外依赖 rlang -------------------------------
`%||%` <- function(x, y) {
  if (is.null(x)) y else x
}

