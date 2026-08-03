<div align="center">

# reg2paper

### From fitted models to publication-ready social-science tables

**A lightweight R reporting toolkit for regression tables, robust standard errors, and diagnostic figures**

[![R](https://img.shields.io/badge/R-4.2%2B-276DC3?logo=r&logoColor=white)](https://www.r-project.org/)
[![Output](https://img.shields.io/badge/output-DOCX%20%7C%20HTML-2F855A)](#quick-start)
[![Inference](https://img.shields.io/badge/standard%20errors-HC1%20robust-7C3AED)](#what-i-built)
[![License](https://img.shields.io/badge/code-MIT-059669)](LICENSE)

[English](README.md) · [中文](README.zh-CN.md)

[20-second result](#the-result-in-20-seconds) · [What I built](#what-i-built) ·
[Workflow](#workflow) · [Quick start](#quick-start) · [Examples](#included-examples) ·
[Limits](#reproducibility-and-limits)

</div>

`reg2paper` turns already fitted `lm()` and `glm()` models into clean regression
tables and diagnostic figures. It is designed for undergraduate social-science
researchers who understand a model formula but should not have to copy
coefficients, standard errors, stars, sample sizes, and fit statistics into
Word by hand.

It is intentionally a script toolkit—not yet an installable CRAN package.

## The result in 20 seconds

Starting with a list of fitted models, one function creates a formatted Word or
HTML table and a diagnostic image. The default uses HC1 heteroskedasticity-
robust standard errors; users can choose table style, labels, notes, fonts, and
whether to render diagnostics.

| Input | Reporting layer | Deliverables |
|---|---|---|
| `lm()` / `glm()` models | `modelsummary` + `flextable` | `.docx` or `.html` regression table |
| Variable labels, style, notes | HC1 robust SE by default | Diagnostic figure (`.png`) |

```r
source("R/reg_report.R")

m1 <- lm(mpg ~ wt, data = mtcars)
m2 <- lm(mpg ~ wt + hp, data = mtcars)

reg_report(
  models = list(m1, m2),
  output_file = "output/my_regression.docx",
  model_names = c("Model 1", "Model 2"),
  title = "Determinants of fuel economy"
)
```

## What I built

| Component | Implementation | Why it matters |
|---|---|---|
| Model intake | Validates one or more fitted `lm` / `glm` objects and column labels | Keeps reporting code separate from model specification |
| Inference | HC1 robust standard errors through `sandwich` and `lmtest` | Makes the default explicit rather than silently reporting conventional SEs |
| Table rendering | `modelsummary` + `flextable` with three-line-table themes | Produces editable `.docx` or `.html` output |
| Style presets | `default`, `ajps`, and `asr` inspired presets | Lets students distinguish presentation choices from estimation choices |
| Diagnostics | `performance`, `see`, `ggplot2`, and `patchwork` | Places basic residual and influence checks beside the table |
| Teaching data | Small, documented public-data subsets | Makes the full workflow runnable without a restricted dataset |

## Workflow

```mermaid
flowchart LR
    A["CSV or classroom dataset"] --> B["Fit lm() or glm()"]
    B --> C["reg_report()\ninput checks + model labels"]
    C --> D["Inference layer\nHC1 robust SE or conventional SE"]
    D --> E["Table renderer\nmodelsummary + flextable"]
    C --> F["Diagnostic renderer\nperformance + see"]
    E --> G["Editable DOCX or HTML table"]
    F --> H["PNG diagnostic figure"]
```

The toolkit reports a model; it does not choose the model, data, controls, or
identification strategy for the user. Diagnostics are prompts for inspection,
not proof that a specification is correct.

## Quick start

Clone or download the repository, set RStudio's working directory to the
project root, and install the dependencies once:

```r
install.packages(c(
  "modelsummary", "performance", "see", "patchwork",
  "sandwich", "lmtest", "flextable", "ggplot2", "purrr"
))
```

For HTML output, install [Pandoc](https://pandoc.org/installing.html) and make
sure `pandoc --version` works in your terminal. Word output does not require an
additional office program.

Then run the minimal example:

```r
source("R/reg_report.R")

m1 <- lm(mpg ~ wt, data = mtcars)
m2 <- lm(mpg ~ wt + hp, data = mtcars)

reg_report(
  models = list(m1, m2),
  output_file = "output/my_regression.docx",
  style = "default",
  robust_se = TRUE,
  model_names = c("Model 1", "Model 2"),
  title = "Determinants of fuel economy"
)
```

## Key options

```r
reg_report(
  models,
  output_file = "regression_results.docx",
  style = "default",
  robust_se = TRUE,
  coef_map = NULL,
  model_names = NULL,
  title = "Regression results",
  notes = NULL,
  table_theme = reg_table_theme(),
  diagnostic = TRUE,
  diagnostic_file = "diagnostic_plots.png"
)
```

| Option | Function | Default / example |
|---|---|---|
| `style` | Table statistics and presentation | `"default"`, `"ajps"`, `"asr"` |
| `robust_se` | Uses HC1 robust SE when `TRUE` | `TRUE` |
| `coef_map` | Replaces raw variable names in the table | `c("income" = "Household income")` |
| `table_theme` | Sets Chinese/English font, size, and alignment | `reg_table_theme()` |
| `diagnostic` | Writes a diagnostic figure alongside the table | `TRUE` |

The `ajps` and `asr` options are classroom-friendly **inspired presets**, not
line-by-line reproductions of either journal's formatting rules.

## Included examples

| Script | Dataset | Demonstrates |
|---|---|---|
| [`examples/demo.R`](examples/demo.R) | `mtcars` | Minimal English regression workflow |
| [`examples/demo_chinese.R`](examples/demo_chinese.R) | `mtcars` | Chinese title, variable labels, and fonts |
| [`examples/demo_social_data.R`](examples/demo_social_data.R) | Gapminder classroom subset | A social-science reporting example |

The repository also includes documented classroom subsets from Gapminder and
Our World in Data. See [`data/README.md`](data/README.md) for sources and
terms.

## Repository map

```text
.
├── R/            reporting function, diagnostics, themes, input helpers
├── data/         documented classroom datasets
├── examples/     runnable R scripts
├── output/       local generated files, ignored by Git
└── README.*.md   English and Chinese documentation
```

## Reproducibility and limits

- All bundled teaching data are public subsets whose source links are recorded
  in [`data/README.md`](data/README.md).
- `robust_se = TRUE` uses HC1 heteroskedasticity-robust standard errors. It is
  not a substitute for clustered, HAC, or survey-design inference.
- A formatted table does not validate a causal claim, a model specification, or
  a data-generating process.
- Font rendering depends on the operating system and installed fonts.
- The repository currently has script-level examples rather than a formal R
  package with `testthat` coverage.

## Roadmap

- Convert to a standard R package and add `testthat`.
- Add clustered standard errors and `fixest` support.
- Add LaTeX/HTML three-line-table workflows and cross-platform smoke tests.

## License

MIT License. Classroom datasets remain subject to their upstream terms.
