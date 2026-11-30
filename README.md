# Reproducible course environment — November 2026

Companion package: **IdSS 0.3.0**, supplied as a source archive in
`packages/`, with a SHA-256 manifest. The course does not install a moving
GitHub branch or use an unrelated globally installed copy.

Use R 4.5.1. From the complete course source directory:

```sh
Rscript --vanilla scripts/setup.R
Rscript --vanilla scripts/build.R all
```

Setup restores the CRAN versions in `renv.lock` into `renv/library/`; it then
installs the checked companion archive into `.course-library/`. Both are
ignored by Git. CRAN restoration requires internet; subsequent course builds
use the installed dependencies and packaged data without live data downloads.
Use `html` or `pdf` instead of `all` for a single format. Pandoc is required;
PDF also needs XeLaTeX. On macOS the build discovers RStudio's bundled Pandoc.
Each format runs in a fresh R session. Existing global packages are unchanged.

The companion package's `DATA-SOURCES.md` and `COPYRIGHTS` notices record
source-specific data terms; the book's own licence does not override them.
An archive checksum mismatch is an error, never a request to fetch newer data.

Maintainers can explicitly select a newly reviewed source archive with
`Rscript --vanilla scripts/update-companion.R /path/to/package_version.tar.gz`.
Then run `scripts/check-companion.R` and rebuild both formats. This maintenance
step updates the SHA-256 manifest; normal course builds never update it.

Older installation/migration notes below are retained as historical context;
the commands above supersede instructions to use GitHub HEAD or AEC_SOURCE_DIR.

---

# Introduction to Time Series

Source repository for Jean-Paul Renne and Alain Monfort's course on time-series econometrics. The published book covers univariate and multivariate models, forecasting, non-stationarity, cointegration, and volatility.

## Companion R package

Course-specific procedures and datasets are supplied by [`IdSS`](https://github.com/jrenne/IdSS). Install the current package before rendering:

```r
install.packages("remotes")
source("R/companion-packages.R"); use_companion_packages()
```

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

From the repository root:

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

## In practice: Chapter 1 pilot

Three discussion activities are embedded in `01-Introduction.Rmd`.
`practice/basics/` contains base-R starter scripts, frozen data and source notes;
`practice/basics-starter.zip` is the student download. Run scripts from the
book root or from the extracted directory containing `practice`.
The HTML build copies these resources to `docs/practice/`.
Instructor analyses remain outside this repository in
`TOKEEP_EcoStat/Instructor_materials/In_practice/Chapter1/`.
After changing starter files, refresh the ZIP from the book root with
`zip -r practice/basics-starter.zip practice/basics -x '*/.DS_Store'`.


Data access for In practice activities must be self-contained: link directly to
the supplied dataset or identify a documented dataset in IdSS/AEC, with original
sources, units and transformations. Referencing an earlier lab is insufficient.
If data acquisition is itself a learning objective, specify the source and
retrieval steps explicitly in the activity.
