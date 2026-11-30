# Run from the course root or the extracted folder containing 'practice'.
nonstat_data <- function(file) {
  path <- file.path("practice", "nonstationarity", "data", file)
  if (!file.exists(path)) stop("Open the folder containing 'practice' as your R working directory.")
  read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
}

plot_transformations <- function(d) {
  old <- par(mfrow = c(3, 2), mar = c(3, 4, 2, 1)); on.exit(par(old))
  for (kind in c("level", "detrended", "difference")) for (name in c("A", "B")) {
    y <- d[[name]]
    transformed <- switch(kind, level = y,
      detrended = residuals(lm(y ~ d$time)), difference = diff(y))
    index <- if (kind == "difference") d$time[-1] else d$time
    plot(index, transformed, type = "l", xlab = "Time index", ylab = "Value",
         main = paste("Series", name, "--", kind))
  }
}

regression_report <- function(x, y) {
  fit <- lm(y ~ x); tab <- summary(fit)$coefficients
  list(fit = fit, table = data.frame(slope = tab["x", "Estimate"],
    conventional_se = tab["x", "Std. Error"],
    conventional_p = tab["x", "Pr(>|t|)"], R_squared = summary(fit)$r.squared,
    residual_acf1 = as.numeric(acf(residuals(fit), lag.max = 1, plot = FALSE)$acf[2])))
}

simulate_spurious <- function(replications = 1000L, sizes = c(80L, 320L), seed = 5512L) {
  set.seed(seed)
  rows <- vector("list", replications * length(sizes)); counter <- 0L
  for (b in seq_len(replications)) {
    x <- cumsum(rnorm(max(sizes))); y <- cumsum(rnorm(max(sizes)))
    for (n in sizes) {
      level <- regression_report(x[1:n], y[1:n])$table
      difference <- regression_report(diff(x[1:n]), diff(y[1:n]))$table
      counter <- counter + 1L
      rows[[counter]] <- data.frame(repetition = b, sample_size = n,
        level_slope = level$slope, level_R2 = level$R_squared,
        level_p = level$conventional_p, difference_R2 = difference$R_squared,
        difference_p = difference$conventional_p)
    }
  }
  do.call(rbind, rows)
}

spurious_summary <- function(d) {
  do.call(rbind, lapply(sort(unique(d$sample_size)), function(n) {
    z <- d[d$sample_size == n, ]
    p1 <- mean(z$level_p < .05); p2 <- mean(z$difference_p < .05)
    data.frame(sample_size = n, replications = nrow(z),
      level_rejection_rate = p1, level_MC_SE = sqrt(p1 * (1 - p1) / nrow(z)),
      difference_rejection_rate = p2, difference_MC_SE = sqrt(p2 * (1 - p2) / nrow(z)))
  }))
}

# OLS ADF regression; its ordinary t reference is not a valid unit-root reference.
base_adf_regression <- function(y, deterministic = "constant", lags = 0L) {
  stopifnot(all(is.finite(y)), lags >= 0L, lags == as.integer(lags),
            length(y) > lags + 5L, deterministic %in% c("constant", "trend"))
  n <- length(y); dy <- diff(y); rows <- (lags + 2L):n
  frame <- data.frame(delta = dy[rows - 1L], level = y[rows - 1L], time = rows - 1L)
  terms <- "level"
  if (deterministic == "trend") terms <- c(terms, "time")
  if (lags > 0L) for (j in 1:lags) {
    name <- paste0("diff_lag", j)
    frame[[name]] <- dy[rows - 1L - j]
    terms <- c(terms, name)
  }
  fit <- lm(reformulate(terms, response = "delta"), data = frame)
  tab <- summary(fit)$coefficients
  statistic <- unname(tab["level", "t value"])
  list(fit = fit, phi_hat = 1 + unname(tab["level", "Estimate"]),
       intercept = unname(coef(fit)["(Intercept)"]),
       se_phi = unname(tab["level", "Std. Error"]), statistic = statistic,
       invalid_student_left_p = pt(statistic, df.residual(fit)))
}

simulate_rw_coefficients <- function(replications = 1000L, sizes = c(80L, 320L), seed = 5503L) {
  set.seed(seed)
  rows <- vector("list", replications * length(sizes)); counter <- 0L; first_path <- NULL
  for (b in seq_len(replications)) {
    path <- c(0, cumsum(rnorm(max(sizes))))
    if (b == 1L) first_path <- data.frame(time = 0:min(sizes), y = path[1:(min(sizes) + 1L)])
    for (n in sizes) {
      fit <- base_adf_regression(path[1:(n + 1L)])
      counter <- counter + 1L
      rows[[counter]] <- data.frame(repetition = b, sample_size = n,
        phi_hat = fit$phi_hat, intercept = fit$intercept, se_phi = fit$se_phi,
        df_statistic = fit$statistic, invalid_student_left_p = fit$invalid_student_left_p)
    }
  }
  list(estimates = do.call(rbind, rows), first_path = first_path)
}

rw_summary <- function(d) {
  do.call(rbind, lapply(sort(unique(d$sample_size)), function(n) {
    z <- d[d$sample_size == n, ]
    p <- mean(z$invalid_student_left_p < .05)
    data.frame(sample_size = n, mean_phi = mean(z$phi_hat),
      fraction_below_one = mean(z$phi_hat < 1),
      invalid_Student_rejection_rate = p, MC_SE = sqrt(p * (1 - p) / nrow(z)))
  }))
}

ar1_forecast <- function(intercept, phi, last, horizon = 12L) {
  path <- numeric(horizon); state <- last
  for (h in seq_len(horizon)) {state <- intercept + phi * state; path[h] <- state}
  path
}

stationarity_grid <- function(d, tunings = c(0L, 4L, 8L)) {
  if (!requireNamespace("urca", quietly = TRUE)) stop("Recomputing tests needs package 'urca'. The saved test-results.csv can be read without it.")
  rows <- list(); index <- 0L
  for (series in c("inflation", "rate")) for (deterministic in c("constant", "trend")) for (q in tunings) {
    y <- d[[series]]
    adf <- urca::ur.df(y, type = if (deterministic == "constant") "drift" else "trend",
                       lags = q, selectlags = "Fixed")
    tau <- if (deterministic == "constant") "tau2" else "tau3"
    pp <- urca::ur.pp(y, type = "Z-tau", model = deterministic, use.lag = q)
    kpss <- urca::ur.kpss(y, type = if (deterministic == "constant") "mu" else "tau", use.lag = q)
    for (test in c("ADF", "PP", "KPSS")) {
      object <- switch(test, ADF = adf, PP = pp, KPSS = kpss)
      statistic <- if (test == "ADF") unname(object@teststat[1, tau]) else unname(object@teststat)
      critical <- if (test == "ADF") unname(object@cval[tau, "5pct"]) else unname(object@cval[1, "5pct"])
      right <- test == "KPSS"
      reject <- if (right) statistic > critical else statistic < critical
      index <- index + 1L
      rows[[index]] <- data.frame(series = series, test = test, deterministic = deterministic,
        null = if (!right) "Unit root" else if (deterministic == "constant") "Level stationarity" else "Trend stationarity",
        tuning_kind = if (test == "ADF") "Lagged differences" else "HAC truncation",
        tuning = q, usable_observations = length(object@res), statistic = statistic,
        critical_5pct = critical, rejection_tail = if (right) "Right" else "Left",
        decision_5pct = if (reject) "Reject H0" else "Do not reject H0",
        ADF_residual_acf1 = if (test == "ADF") as.numeric(acf(object@res, lag.max = 1, plot = FALSE)$acf[2]) else NA_real_)
    }
  }
  do.call(rbind, rows)
}
