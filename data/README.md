# 课堂演示数据说明

本文件夹提供几个适合社科 R 语言课程使用的 CSV 数据。它们不是完整数据库，而是为了课堂演示回归表格、变量解释和诊断图而整理的小型样本。

## 文件说明

| 文件 | 来源 | 主题 |
| --- | --- | --- |
| `gapminder_classroom.csv` | Gapminder teaching data / Plotly Gapminder dataset | 国家发展、人口、人均 GDP、预期寿命 |
| `owid_democracy_classroom.csv` | Our World in Data Grapher, Electoral democracy index | 国家年度选举民主指数 |
| `owid_women_parliament_classroom.csv` | Our World in Data Grapher, Seats held by women in national parliaments | 女性议员席位比例 |

## 原始来源链接

- Gapminder classroom data: https://raw.githubusercontent.com/plotly/datasets/master/gapminderDataFiveYear.csv
- Electoral democracy index: https://ourworldindata.org/grapher/electoral-democracy-index.csv
- Women in parliament: https://ourworldindata.org/grapher/seats-held-by-women-in-national-parliaments.csv

## 读取示例

```r
gap <- read.csv("data/gapminder_classroom.csv")
demo <- read.csv("data/owid_democracy_classroom.csv")
women <- read.csv("data/owid_women_parliament_classroom.csv")
```

课堂演示建议先使用 `gapminder_classroom.csv`，因为变量最直观，适合解释“因变量”和“自变量”。
