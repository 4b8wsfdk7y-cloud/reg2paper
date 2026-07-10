# utils.R
# reg2paper 的辅助函数：依赖检查、输入检查、稳健标准误、文件路径检查等。

# 检查并提示需要安装的 R 包 -------------------------------------------------
check_required_packages <- function() {
  required_pkgs <- c(
    "modelsummary", "performance", "see", "patchwork",
    "sandwich", "lmtest", "flextable", "ggplot2", "purrr"
  )

  missing_pkgs <- required_pkgs[!vapply(required_pkgs, requireNamespace, logical(1), quietly = TRUE)]

  if (length(missing_pkgs) > 0) {
    stop(
      "缺少以下 R 包：", paste(missing_pkgs, collapse = ", "), "\n",
      "请先运行：install.packages(c(",
      paste(sprintf('"%s"', missing_pkgs), collapse = ", "),
      "))",
      call. = FALSE
    )
  }

  invisible(TRUE)
}

# 将单个模型或 list 统一整理成 list -----------------------------------------
normalize_models <- function(models) {
  if (inherits(models, c("lm", "glm"))) {
    models <- list(models)
  }

  if (!is.list(models) || length(models) == 0) {
    stop("`models` 必须是 lm/glm 对象组成的 list，例如 list(m1, m2, m3)。", call. = FALSE)
  }

  models
}

# 判断模型类型是否被支持 ------------------------------------------------------
is_supported_model <- function(model) {
  inherits(model, c("lm", "glm"))
}

# 检查所有模型是否为 lm/glm ---------------------------------------------------
validate_models <- function(models) {
  ok <- purrr::map_lgl(models, is_supported_model)

  if (!all(ok)) {
    bad_index <- which(!ok)
    stop(
      "以下位置的对象不是 lm 或 glm 模型：",
      paste(bad_index, collapse = ", "),
      "。请确认 `models` 中只放入 lm()/glm() 的结果。",
      call. = FALSE
    )
  }

  invisible(TRUE)
}

# 检查并规范输出文件路径 ------------------------------------------------------
check_output_file <- function(output_file, allowed_ext = c("docx", "html")) {
  if (!is.character(output_file) || length(output_file) != 1 || !nzchar(output_file)) {
    stop("`output_file` 必须是一个非空文件名，例如 'output/results.docx'。", call. = FALSE)
  }

  ext <- tolower(tools::file_ext(output_file))
  if (!ext %in% allowed_ext) {
    stop(
      "目前只支持以下输出格式：",
      paste(paste0(".", allowed_ext), collapse = " / "),
      "。你提供的是：", output_file,
      call. = FALSE
    )
  }

  out_dir <- dirname(output_file)
  if (!dir.exists(out_dir)) {
    ok <- dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
    if (!ok) {
      stop("无法创建输出文件夹：", out_dir, "。请检查路径权限。", call. = FALSE)
    }
  }

  if (file.access(out_dir, mode = 2) != 0) {
    stop("输出文件夹不可写：", out_dir, "。请换一个有写入权限的位置。", call. = FALSE)
  }

  normalizePath(output_file, mustWork = FALSE)
}

# 检查图片文件路径 ------------------------------------------------------------
check_image_file <- function(image_file) {
  if (!is.character(image_file) || length(image_file) != 1 || !nzchar(image_file)) {
    stop("`diagnostic_file` 必须是一个非空图片文件名。", call. = FALSE)
  }

  ext <- tolower(tools::file_ext(image_file))
  if (!ext %in% c("png", "jpg", "jpeg", "pdf")) {
    stop("诊断图目前建议保存为 .png/.jpg/.jpeg/.pdf。", call. = FALSE)
  }

  out_dir <- dirname(image_file)
  if (!dir.exists(out_dir)) {
    ok <- dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
    if (!ok) {
      stop("无法创建诊断图输出文件夹：", out_dir, "。请检查路径权限。", call. = FALSE)
    }
  }

  if (file.access(out_dir, mode = 2) != 0) {
    stop("诊断图输出文件夹不可写：", out_dir, "。请换一个有写入权限的位置。", call. = FALSE)
  }

  normalizePath(image_file, mustWork = FALSE)
}

# 生成 HC1 稳健标准误矩阵 -----------------------------------------------------
make_vcov_list <- function(models, robust_se = TRUE) {
  if (!isTRUE(robust_se)) {
    return(NULL)
  }

  purrr::map(models, ~ sandwich::vcovHC(.x, type = "HC1"))
}

# 使用 lmtest 输出稳健系数检验结果，供课堂讲解或调试使用 -----------------------
robust_coeftest <- function(model, type = "HC1") {
  validate_models(list(model))
  vcov_mat <- sandwich::vcovHC(model, type = type)
  lmtest::coeftest(model, vcov. = vcov_mat)
}

# 构造完整 coef_map：只映射用户指定变量，未指定变量仍保留 ----------------------
build_complete_coef_map <- function(models, coef_map = NULL, show_intercept = TRUE) {
  coef_names <- purrr::map(models, ~ names(stats::coef(.x)))
  coef_names <- unlist(coef_names, use.names = FALSE)
  coef_names <- unique(coef_names)

  if (!isTRUE(show_intercept)) {
    coef_names <- setdiff(coef_names, "(Intercept)")
  }

  if (length(coef_names) == 0) {
    return(NULL)
  }

  clean_names <- coef_names
  clean_names[coef_names == "(Intercept)"] <- "常数项"

  if (!is.null(coef_map)) {
    if (is.null(names(coef_map)) || any(!nzchar(names(coef_map)))) {
      stop("`coef_map` 必须是命名向量，例如 c('edu' = '受教育年限')。", call. = FALSE)
    }

    matched <- coef_names %in% names(coef_map)
    clean_names[matched] <- unname(coef_map[coef_names[matched]])
  }

  stats::setNames(clean_names, coef_names)
}

# 检查模型列名 ----------------------------------------------------------------
check_model_names <- function(models, model_names = NULL) {
  if (is.null(model_names)) {
    return(paste0("模型", seq_along(models)))
  }

  if (!is.character(model_names) || length(model_names) != length(models)) {
    stop("`model_names` 的长度必须与模型数量一致。", call. = FALSE)
  }

  model_names
}
