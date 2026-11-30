# Reproducible course environment — November 2026

Companion package: **IdSS 0.3.0**, supplied as a source archive in
`packages/`, with a SHA-256 manifest. The course does not install a moving
GitHub branch or use an unrelated globally installed copy.

Use R 4.5.1 to match the recorded environment. Download and extract the course
source, then open `TimeSeries_Bookdown.Rproj` in RStudio. In the RStudio Console,
run the setup once:

```r
source("scripts/setup.R")
```

At the start of each session, select the course packages and load IdSS:

```r
source("R/companion-packages.R")
use_companion_packages()
library(IdSS)
```

Setup restores the CRAN versions in `renv.lock` into `renv/library/`; it then
installs the checked companion archive into `.course-library/`. Both are
ignored by Git. CRAN restoration requires internet; subsequent course builds
use the installed dependencies and packaged data without live data downloads.
The complete book can also be rebuilt from the RStudio Console (see below). Pandoc is required;
PDF also needs XeLaTeX. On macOS the build discovers RStudio's bundled Pandoc.
Each format runs in a fresh R session. Existing global packages are unchanged.

The companion package's `DATA-SOURCES.md` and `COPYRIGHTS` notices record
source-specific data terms; the book's own licence does not override them.
An archive checksum mismatch is an error, never a request to fetch newer data.

Maintainers can explicitly select a newly reviewed source archive with
`Rscript --vanilla scripts/update-companion.R /path/to/package_version.tar.gz`.
Then run `scripts/check-companion.R` and rebuild both formats. This maintenance
step updates the SHA-256 manifest; normal course builds never update it.

---

# Introduction to Time Series

Source repository for Jean-Paul Renne and Alain Monfort's course on time-series econometrics. The published book covers univariate and multivariate models, forecasting, nonstationarity, cointegration, volatility, regime switching, and state-space filtering and smoothing.

## Companion R package

Course-specific procedures and datasets are supplied by the checked **IdSS 0.3.0** archive. Use the setup workflow above before rendering; `R/companion-packages.R` then selects that installation. The [IdSS repository](https://github.com/jrenne/IdSS) documents the package, but normal builds do not install its current development branch.

The book also uses standard CRAN packages, including `AER` for the `FrozenJuice` teaching dataset.

## Editorial conventions

Use sentence case for headings and named results, retaining capitals in acronyms
and proper names. Use full cross-reference labels (Equation, Definition,
Proposition, Figure, Table, Section, Chapter). Use `\operatorname{Var}` and
`\operatorname{Cov}` for variance and covariance. Use ARMA-X in prose and retain
actual R function and argument names in code. Preserve existing section anchors
when revising heading wording.

Method explanations belong in ordinary subsections. Definitions, formal results,
and worked examples retain their established semantic frames; exercise sections
follow the conventions below. Regression results should be numbered tables,
not console text formatted as a table.

## Figure conventions

Figures use black and grey only. Multi-panel figures carry lettered panel
headings, while the numbered Bookdown caption provides the complete
description, line-style key, sample definition, and data source. Plot images do
not contain a redundant overall title or source note.

## Building the book

With the course project open in RStudio, run:

```r
source("scripts/build.R")
```

This rebuilds HTML and PDF. The equivalent commands for automated builds are:

```sh
Rscript --vanilla scripts/build.R html
Rscript --vanilla scripts/build.R pdf
Rscript --vanilla scripts/build.R all
```

The public build is controlled by `index.Rmd` and writes the student edition to `docs/`. RStudio's bundled Pandoc is detected automatically on macOS.

## Problem sets

Each chapter collects its exercises consecutively under a single level-two
`Exercises` heading. Do not add subsection headings to separate problem sets,
exam years, or individual exercises. Keep exercise titles, numbering, and source
metadata within the exercise blocks.

PS1–PS4 and the fourteen true/false questions from the 2024 and 2025 exams are integrated into the relevant chapters of the public book with the same presentation used by the EcoStat course. Public files under `exercises/` contain statements only. Private hints and solutions remain outside this repository in:

```text
/Users/jrenne/Library/CloudStorage/Dropbox/Teaching/Macroeconometrics/Exercises/Instructor_materials/TimeSeries_Bookdown
```

Set `params: show_solutions: true` in `index.Rmd` and use `scripts/build.R` to create the private instructor edition. The script stages and renders that edition outside the public repository so solutions cannot accidentally be published.

The original LaTeX and PDF problem sets remain in `Macroeconometrics/Exercises`; the 2024 and 2025 exam sources remain in `Macroeconometrics/Exams/2024` and `Macroeconometrics/Exams/2025`. They are retained as an archive. Corrections made during migration are summarized in `exercises/README.md`.

The public PDF build also checks the complete final TeX log. A LaTeX warning or any
`Overfull`/`Underfull` box makes the build fail. The check can be repeated with
`Rscript --vanilla scripts/check-pdf-layout.R` after building the PDF. GitHub
retains that log as the `course-latex-log` artifact.

The complete review of all nine chapters, the appendix and 39 exercise/answer pairs is recorded in `FULL_REVIEW_2026_11_27.txt`. It includes corrected real-GDP construction, data definitions, initial-condition algebra, inference qualifications and rerun examples.

## In practice activities

All nine chapters use the same six-part format: Context, Data, Question,
Before running the code, Explore, Starter code. The introduction explains the
classroom workflow and the use of AI as a support for verifiable reasoning.
Each chapter ends with a five-point Chapter summary, before any Exercises.
Practice callouts and chapter summaries follow the natural PDF pagination.
The shared callout style reserves a few opening lines to avoid an isolated title.
Use this page-breakable style; do not add local page fixes,
fixed-height spacing, or whole-summary keep-together constraints to fit a
particular render. Existing breaks at chapter/exercise boundaries are structural.

| Chapter | Activities | Directory below `practice/` |
|:--|--:|:--|
| 1. Basics | 3 | `basics/` |
| 2. Univariate models | 4 | `univariate/` |
| 3. VAR models | 4 | `multivariate/` |
| 4. Forecasting | 4 | `forecasting/` |
| 5. Nonstationary processes | 4 | `nonstationarity/` |
| 6. Cointegration | 4 | `cointegration/` |
| 7. ARCH and GARCH | 4 | `volatility/` |
| 8. Regime switching | 4 | `regimes/` |
| 9. State-space models | 4 | `kalman/` |

Each directory contains independent base-R starters, saved CSV inputs and
`data/SOURCES.txt`. Its matching `<directory>-starter.zip` is the student
download. Run scripts from the book root or from the extracted directory
containing `practice`. The HTML build copies all resources to `docs/practice/`.
After editing starter files, refresh the corresponding ZIP from the book root;
for example, `zip -r practice/basics-starter.zip practice/basics -x '*/.DS_Store'`.

Data access must be self-contained: link directly to supplied data or identify
a documented IdSS/AEC dataset, with sources, units and transformations. Referring
to an earlier lab is insufficient. If acquisition is itself a learning objective,
specify the source and retrieval steps explicitly.

Saved results keep the default exercises independent of package installation
and lengthy estimation. Optional stationarity-test recomputation uses `urca`
in Chapter 5; optional Phillips–Ouliaris recomputation uses `tseries` in Chapter 6.
Forecast records distinguish origin, target and parameter cutoff. The examples
using revised historical data or full-sample fits are labeled accordingly.
Regime and Kalman simulations use known parameters; GDP-trend settings are
sensitivity choices. Normal-reference DM results for nested models remain
illustrative. Gaussian return bands and state intervals retain their distinct
interpretations.

Instructor analyses, private simulation mechanisms and validation scripts remain
outside this repository in `TOKEEP_EcoStat/Instructor_materials/In_practice/Chapter1/`
through `Chapter9/`. They are excluded from the student archives and public build.
