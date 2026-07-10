# examples/demo.R
# 完整演示：使用 R 内置数据集 mtcars，不依赖外部数据。
# 运行方式：请先把工作目录设置为 reg2paper 项目根目录，然后逐行运行本脚本。

source("R/reg_report.R")

dir.create("output", showWarnings = FALSE)

# 场景一：基础用法 ------------------------------------------------------------
# 用 3 个线性回归模型比较不同自变量组合对汽车油耗 mpg 的解释力。
# 回归公式写法：lm(因变量 ~ 自变量1 + 自变量2, data = 数据集)
# 下面 3 行中：
# - 因变量是 mpg，表示汽车油耗
# - 自变量是 wt、hp、am，分别表示车重、马力、是否手动挡
m1 <- lm(mpg ~ wt, data = mtcars)
m2 <- lm(mpg ~ wt + hp, data = mtcars)
m3 <- lm(mpg ~ wt + hp + am, data = mtcars)

reg_report(
  models = list(m1, m2, m3),
  output_file = "output/demo_basic.docx",
  model_names = c("模型1", "模型2", "模型3"),
  title = "基础回归结果：汽车油耗的影响因素",
  table_theme = reg_table_theme(
    chinese_font = "Microsoft YaHei",
    english_font = "Times New Roman",
    font_size = 10,
    note_size = 9
  ),
  diagnostic = TRUE,
  diagnostic_file = "output/demo_basic_diagnostics.png"
)

# 场景二：进阶用法 ------------------------------------------------------------
# 使用 HC1 稳健标准误，并把英文变量名映射为适合论文展示的中文变量名。
# 这里仍然是 mpg 作为因变量，wt、hp、am 作为自变量。
coef_labels <- c(
  "wt" = "车重",
  "hp" = "马力",
  "am" = "手动挡"
)

reg_report(
  models = list(m1, m2, m3),
  output_file = "output/demo_advanced.html",
  style = "ajps",
  robust_se = TRUE,
  coef_map = coef_labels,
  model_names = c("基准模型", "加入马力", "完整模型"),
  title = "进阶回归结果：稳健标准误与变量名美化",
  notes = "数据来源：R 内置 mtcars 数据集。",
  diagnostic = FALSE
)

# 场景三：单独生成诊断图 ------------------------------------------------------
# 如果已经有回归表，只想检查模型假设，可以直接调用 diagnostic_plot()。
diagnostic_plot(
  models = list(m3),
  diagnostic_file = "output/demo_single_model_diagnostic.png",
  model_names = "完整模型"
)

message("demo.R 运行结束。请查看 output/ 文件夹。")
