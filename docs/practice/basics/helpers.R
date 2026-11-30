# Shared tools. Run scripts from the book root or the extracted starter folder.
practice_data <- function(file) {
  path <- file.path("practice", "basics", "data", file)
  if (!file.exists(path)) stop("Open the folder containing 'practice' as your R working directory.")
  read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
}

# Sample autocovariances use denominator T, as in the chapter.
nw_lrv <- function(x, q) {
  stopifnot(is.numeric(x), all(is.finite(x)), length(x) > 1L,
            length(q) == 1L, is.finite(q), q == as.integer(q),
            q >= 0L, q < length(x))
  n <- length(x)
  z <- x - mean(x)
  result <- sum(z^2) / n
  if (q > 0L) {
    for (j in seq_len(q)) {
      gamma_j <- sum(z[(j + 1L):n] * z[seq_len(n - j)]) / n
      result <- result + 2 * (1 - j / (q + 1)) * gamma_j
    }
  }
  result
}

mean_intervals <- function(x, qs = c(4L, 8L, 12L, 20L)) {
  stopifnot(length(x) > max(qs), all(is.finite(x)))
  n <- length(x)
  se <- c(sd(x) / sqrt(n), sqrt(vapply(qs, function(q) nw_lrv(x, q), numeric(1)) / n))
  data.frame(method = c("Independence", paste0("Newey-West q=", qs)),
             mean = mean(x), se = se,
             lower = mean(x) - qnorm(.975) * se,
             upper = mean(x) + qnorm(.975) * se)
}

plot_intervals <- function(tab) {
  positions <- rev(seq_len(nrow(tab)))
  plot(tab$mean, positions, xlim = range(tab$lower, tab$upper),
       ylim = c(.5, nrow(tab) + .5), yaxt = "n", ylab = "", pch = 19,
       xlab = "Mean quarterly GDP growth (%, not annualized)")
  axis(2, at = positions, labels = tab$method, las = 1, cex.axis = .8)
  segments(tab$lower, positions, tab$upper, positions, lwd = 2)
  abline(v = tab$mean[1], lty = 3, col = "grey50")
}
