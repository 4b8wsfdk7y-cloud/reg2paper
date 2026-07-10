# examples/demo_chinese.R
# 中文变量名演示：展示中文变量、中文标题和 Word 输出。
# 运行方式：请先把工作目录设置为 reg2paper 项目根目录，然后逐行运行本脚本。

source("R/reg_report.R")

dir.create("output", showWarnings = FALSE)

# 把 mtcars 整理成带中文变量名的数据框。
cars_cn <- transform(
  mtcars,
  `每加仑英里数` = mpg,
  `车重` = wt,
  `马力` = hp,
  `手动挡` = am
)

# 在公式中使用中文变量名时，需要用反引号包住变量名。
# 回归公式写法：lm(因变量 ~ 自变量1 + 自变量2, data = 数据集)
# 下面 3 行中：
# - 因变量是 `每加仑英里数`
# - 自变量是 `车重`、`马力`、`手动挡`
m_cn1 <- lm(`每加仑英里数` ~ `车重`, data = cars_cn)
m_cn2 <- lm(`每加仑英里数` ~ `车重` + `马力`, data = cars_cn)
m_cn3 <- lm(`每加仑英里数` ~ `车重` + `马力` + `手动挡`, data = cars_cn)

reg_report(
  models = list(m_cn1, m_cn2, m_cn3),
  output_file = "output/demo_chinese.docx",
  style = "asr",
  robust_se = TRUE,
  coef_map = c(
    "车重" = "车重（千磅）",
    "马力" = "发动机马力",
    "手动挡" = "手动挡（1=是）"
  ),
  model_names = c("模型1", "模型2", "模型3"),
  title = "中文变量名回归表演示",
  notes = "本表用于演示中文变量名在 Word 表格中的显示。",
  table_theme = reg_table_theme(
    chinese_font = "Microsoft YaHei",
    english_font = "Times New Roman",
    font_size = 10,
    note_size = 9
  ),
  diagnostic = TRUE,
  diagnostic_file = "output/demo_chinese_diagnostics.png"
)

message("demo_chinese.R 运行结束。请查看 output/ 文件夹。")
