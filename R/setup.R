source("R/companion-packages.R")
use_companion_packages()

configure_code_display <- function(show_code_in_pdf) {
  if (!is.logical(show_code_in_pdf) || length(show_code_in_pdf) != 1L || is.na(show_code_in_pdf)) stop("Set params: show_code_in_pdf to true or false in index.Rmd")
  hide_pdf_code <- knitr::is_latex_output() && !isTRUE(show_code_in_pdf)
  knitr::opts_hooks$set(timeseries_hide_pdf_code = function(options) {
    if (isTRUE(options$timeseries_hide_pdf_code)) options$echo <- FALSE
    options
  })
  knitr::opts_chunk$set(timeseries_hide_pdf_code = hide_pdf_code)
  invisible(NULL)
}

knitr::opts_hooks$set(course_seed = function(options) {
  if (isTRUE(options$course_seed)) {
    chars <- utf8ToInt(options$label)
    set.seed(1000L + sum(chars * seq_along(chars)))
  }
  options
})
knitr::opts_chunk$set(course_seed = TRUE, error = FALSE)

# Figure conventions used throughout the course. Captions belong to Bookdown;
# plot regions contain only axis labels, legends, and lettered panel headings.
panel_title <- function(letter, title) {
  paste0("(", letter, ") ", title)
}

course_greys <- c("black", "grey45", "grey70", "grey85")

# Figures fit the text width even inside a framed example.
knitr::opts_chunk$set(out.width = "95%", fig.align = "center")

# Multipage statistical tables use existing knitr support and compact spacing.
statistical_table <- function(x, ...) {
  if (!knitr::is_latex_output()) return(knitr::kable(x, ...))
  table <- knitr::kable(x, ..., format = "latex", booktabs = TRUE,
                        longtable = TRUE)
  lines <- strsplit(as.character(table), "\n", fixed = TRUE)[[1]]
  top <- match("\\toprule", lines)
  middle <- match("\\midrule", lines)
  stopifnot(!is.na(top), !is.na(middle))
  # The first header includes the caption; continuation pages repeat columns.
  lines <- c(lines[seq_len(middle)], "\\endfirsthead",
    lines[seq.int(top, middle)], "\\endhead", lines[-seq_len(middle)])
  knitr::asis_output(paste0("\\begingroup\n\\small\n",
    "\\setlength{\\tabcolsep}{3pt}\n", paste(lines, collapse = "\n"),
    "\n\\endgroup\n"))
}
