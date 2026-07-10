# examples/demo_social_data.R
# 使用项目 data/ 文件夹中的课堂社科数据演示 reg2paper。
# 运行方式：请先把工作目录设置为 reg2paper 项目根目录，然后运行本脚本。

source("R/reg_report.R")

dir.create("output", showWarnings = FALSE)

# 读取课堂数据 ---------------------------------------------------------------
gap <- read.csv("data/gapminder_classroom.csv")

# 明确填写因变量和自变量 -----------------------------------------------------
# 回归公式写法：lm(因变量 ~ 自变量1 + 自变量2, data = 数据集)
# 这里的因变量是 life_expectancy，表示预期寿命。
# 这里的自变量是 gdp_per_capita 和 population，表示人均 GDP 和人口规模。
m1 <- lm(life_expectancy ~ gdp_per_capita, data = gap)
m2 <- lm(life_expectancy ~ gdp_per_capita + population, data = gap)

# 把英文变量名改成论文表格里更容易读懂的中文名称。
coef_labels <- c(
  "gdp_per_capita" = "人均 GDP",
  "population" = "人口规模"
)

reg_report(
  models = list(m1, m2),
  output_file = "output/demo_social_data.docx",
  style = "default",
  robust_se = TRUE,
  coef_map = coef_labels,
  model_names = c("模型1", "模型2"),
  title = "国家发展水平与预期寿命",
  notes = "课堂演示数据：Gapminder classroom subset。",
  table_theme = reg_table_theme(
    chinese_font = "Microsoft YaHei",
    english_font = "Times New Roman",
    font_size = 10,
    note_size = 9
  ),
  diagnostic = TRUE,
  diagnostic_file = "output/demo_social_data_diagnostics.png"
)

message("demo_social_data.R 运行结束。请查看 output/ 文件夹。")
