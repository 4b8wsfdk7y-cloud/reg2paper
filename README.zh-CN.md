<div align="center">

# reg2paper

### 从已拟合的模型到接近论文规范的社科回归表

**一个用于回归表、稳健标准误与诊断图的轻量 R 报告工具**

[![R](https://img.shields.io/badge/R-4.2%2B-276DC3?logo=r&logoColor=white)](https://www.r-project.org/)
[![Output](https://img.shields.io/badge/output-DOCX%20%7C%20HTML-2F855A)](README.md#quick-start)
[![Inference](https://img.shields.io/badge/standard%20errors-HC1%20robust-7C3AED)](README.md#what-i-built)
[![License](https://img.shields.io/badge/code-MIT-059669)](LICENSE)

[English](README.md) · [中文](README.zh-CN.md)

[20 秒结论](#20-秒结论) · [我做了什么](#我做了什么) · [工作流](#工作流) ·
[快速开始](#快速开始) · [示例](#内置示例) · [限制](#可复现性与限制)

</div>

`reg2paper` 把已经拟合好的 `lm()` 或 `glm()` 模型变成可编辑的回归表和诊断图。它面向已经理解回归公式、但不该再手动把系数、标准误、显著性星号、样本量和拟合统计量复制进 Word 的社科本科生。

这是一个脚本工具包，不是已经发布到 CRAN 的 R package。

## 20 秒结论

将一组已拟合模型传入一个函数，即可得到格式化的 Word 或 HTML 表格，以及一张诊断图。默认采用 HC1 异方差稳健标准误；用户可修改表格风格、变量标签、注释、字体，并选择是否输出诊断图。

| 输入 | 报告层 | 输出 |
|---|---|---|
| `lm()` / `glm()` 模型 | `modelsummary` + `flextable` | `.docx` 或 `.html` 回归表 |
| 变量标签、风格、注释 | 默认 HC1 robust SE | 诊断图（`.png`） |

```r
source("R/reg_report.R")

m1 <- lm(mpg ~ wt, data = mtcars)
m2 <- lm(mpg ~ wt + hp, data = mtcars)

reg_report(
  models = list(m1, m2),
  output_file = "output/my_regression.docx",
  model_names = c("模型 1", "模型 2"),
  title = "汽车油耗的影响因素"
)
```

## 我做了什么

| 模块 | 实现 | 为什么重要 |
|---|---|---|
| 模型输入 | 检查一个或多个已拟合的 `lm` / `glm` 对象及列名 | 把报告代码与模型设定分开 |
| 推断 | 通过 `sandwich` 和 `lmtest` 计算 HC1 robust SE | 不会悄悄把常规标准误当成默认输出 |
| 表格渲染 | `modelsummary` + `flextable`，并设置三线表主题 | 输出可编辑的 `.docx` 或 `.html` |
| 风格预设 | `default`、`ajps`、`asr` | 帮助学生理解呈现选择与估计选择不同 |
| 诊断 | `performance`、`see`、`ggplot2`、`patchwork` | 在表格旁保留基本残差和影响点检查 |
| 教学数据 | 小型、注明来源的公开数据子集 | 无需受限数据也能跑完整流程 |

## 工作流

```mermaid
flowchart LR
    A["CSV 或课堂数据"] --> B["拟合 lm() 或 glm()"]
    B --> C["reg_report()\n输入检查 + 模型列名"]
    C --> D["推断层\nHC1 robust SE 或常规 SE"]
    D --> E["表格渲染\nmodelsummary + flextable"]
    C --> F["诊断图渲染\nperformance + see"]
    E --> G["可编辑 DOCX 或 HTML 表格"]
    F --> H["PNG 诊断图"]
```

工具负责报告一个模型，不替用户选择模型、数据、控制变量或识别策略。诊断图提示需要检查的地方，并不证明模型设定正确。

## 快速开始

下载或 clone 仓库，在 RStudio 中将 working directory 设为项目根目录，然后首次安装依赖：

```r
install.packages(c(
  "modelsummary", "performance", "see", "patchwork",
  "sandwich", "lmtest", "flextable", "ggplot2", "purrr"
))
```

如需 HTML 输出，请安装 [Pandoc](https://pandoc.org/installing.html)，并确认终端中 `pandoc --version` 可以运行。Word 输出不需要额外办公软件。

最小可运行示例：

```r
source("R/reg_report.R")

m1 <- lm(mpg ~ wt, data = mtcars)
m2 <- lm(mpg ~ wt + hp, data = mtcars)

reg_report(
  models = list(m1, m2),
  output_file = "output/my_regression.docx",
  style = "default",
  robust_se = TRUE,
  model_names = c("模型 1", "模型 2"),
  title = "汽车油耗的影响因素"
)
```

## 关键参数

```r
reg_report(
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
)
```

| 参数 | 作用 | 默认值 / 例子 |
|---|---|---|
| `style` | 控制统计量和表格呈现 | `"default"`、`"ajps"`、`"asr"` |
| `robust_se` | `TRUE` 时使用 HC1 robust SE | `TRUE` |
| `coef_map` | 把原始变量名替换为展示名 | `c("income" = "家庭收入")` |
| `table_theme` | 设置中英文字体、字号、对齐方式 | `reg_table_theme()` |
| `diagnostic` | 在表格外另存诊断图 | `TRUE` |

`ajps` 与 `asr` 是方便课堂使用的 **inspired presets**，不是逐项复刻期刊的排版规范。

## 内置示例

| 脚本 | 数据 | 展示内容 |
|---|---|---|
| [`examples/demo.R`](examples/demo.R) | `mtcars` | 最小的英文回归流程 |
| [`examples/demo_chinese.R`](examples/demo_chinese.R) | `mtcars` | 中文标题、变量标签和字体 |
| [`examples/demo_social_data.R`](examples/demo_social_data.R) | Gapminder 教学子集 | 社科报告示例 |

仓库还提供来自 Gapminder 和 Our World in Data 的课堂数据子集；数据来源和条款见 [`data/README.md`](data/README.md)。

## 目录结构

```text
.
├── R/            报告主函数、诊断、主题和输入辅助函数
├── data/         注明来源的课堂数据
├── examples/     可直接运行的 R 脚本
├── output/       本地生成文件，默认不纳入 Git
└── README.*.md   中英文说明文档
```

## 可复现性与限制

- 所有附带的教学数据都是公开子集，来源链接记录在 [`data/README.md`](data/README.md)；
- `robust_se = TRUE` 使用 HC1 异方差稳健标准误，不能代替 clustered、HAC 或 survey-design inference；
- 一张排版良好的表格不验证因果主张、模型设定或数据生成过程；
- 输出字体依赖于操作系统和已安装字体；
- 当前仓库是脚本级示例，尚未成为带 `testthat` 覆盖的正式 R package。

## Roadmap

- 转换为标准 R package 并加入 `testthat`；
- 增加 clustered standard errors 和 `fixest` 支持；
- 增加 LaTeX/HTML 三线表工作流与跨平台 smoke test。

## 许可

MIT License。课堂数据仍受其上游来源条款约束。
