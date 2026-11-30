# Run from the book root or the extracted folder containing 'practice'.
univariate_data <- function(file) {
  path <- file.path("practice", "univariate", "data", file)
  if (!file.exists(path)) stop("Open the folder containing 'practice' as your R working directory.")
  read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
}

plot_diagnostics <- function(x, label) {
  old <- par(mfrow = c(3, 1), mar = c(3, 4, 2, 1))
  on.exit(par(old))
  plot(x, type = "l", main = label, xlab = "Observation", ylab = "Value")
  acf(x, lag.max = 20, main = "Sample ACF", ci.col = "grey50")
  pacf(x, lag.max = 20, main = "Sample PACF", ci.col = "grey50")
}

# Numerator coefficients use R's convention: + theta_j * epsilon_(t-j).
# beta[1] is the impact numerator; phi contains AR coefficients only.
dynamic_response <- function(phi = numeric(), beta = 1, horizon = 20L) {
  stopifnot(horizon >= 0, horizon == as.integer(horizon),
            length(beta) >= 1L, all(is.finite(c(phi, beta))))
  response <- numeric(horizon + 1L)
  for (h in 0:horizon) {
    if (h < length(beta)) response[h + 1L] <- beta[h + 1L]
    for (j in seq_along(phi)) {
      if (h >= j) response[h + 1L] <- response[h + 1L] + phi[j] * response[h - j + 1L]
    }
  }
  response
}

arma_parts <- function(fit) {
  b <- coef(fit)
  list(phi = unname(b[grepl("^ar[0-9]+$", names(b))]),
       theta = unname(b[grepl("^ma[0-9]+$", names(b))]))
}

lag_values <- function(x, k) {
  stopifnot(k >= 0L, k < length(x), k == as.integer(k))
  if (k == 0L) return(x)
  c(rep(NA_real_, k), head(x, -k))
}

fit_weather_models <- function(d) {
  frame <- data.frame(y = d$growth, date = as.Date(d$date))
  for (k in 1:3) frame[[paste0("y_lag", k)]] <- lag_values(d$growth, k)
  for (k in 0:3) frame[[paste0("x_lag", k)]] <- lag_values(d$fdd, k)
  frame <- frame[complete.cases(frame), ]
  # A common set of dates is used for both conditional OLS fits.
  dl <- lm(y ~ x_lag0 + x_lag1 + x_lag2 + x_lag3, data = frame)
  arx <- lm(y ~ y_lag1 + y_lag2 + y_lag3 + x_lag0 + x_lag1, data = frame)
  list(frame = frame, distributed_lag = dl, arx = arx)
}

weather_responses <- function(fits, horizon = 24L) {
  b1 <- coef(fits$distributed_lag)
  b2 <- coef(fits$arx)
  r1 <- dynamic_response(beta = unname(b1[paste0("x_lag", 0:3)]), horizon = horizon)
  r2 <- dynamic_response(phi = unname(b2[paste0("y_lag", 1:3)]),
                         beta = unname(b2[paste0("x_lag", 0:1)]), horizon = horizon)
  data.frame(horizon = 0:horizon, dl_growth = r1, arx_growth = r2,
             dl_price_pct = 100 * expm1(cumsum(r1) / 100),
             arx_price_pct = 100 * expm1(cumsum(r2) / 100))
}

compare_response_plots <- function(horizon, growth, level, labels, time_unit,
                                   growth_label, level_label) {
  old <- par(mfrow = c(2, 1), mar = c(4, 4, 2, 1))
  on.exit(par(old))
  matplot(horizon, growth, type = "l", lty = 1:ncol(growth), col = c("black", "grey45"),
          lwd = 2, xlab = time_unit, ylab = growth_label)
  abline(h = 0, col = "grey75")
  legend("topright", labels, lty = 1:ncol(growth), col = c("black", "grey45"), lwd = 2, bty = "n", cex = .8)
  matplot(horizon, level, type = "l", lty = 1:ncol(level), col = c("black", "grey45"),
          lwd = 2, xlab = time_unit, ylab = level_label)
  abline(h = 0, col = "grey75")
}

fit_arma_grid <- function(y, max_order = 3L) {
  stopifnot(all(is.finite(y)), length(y) > 20L)
  fits <- list(); records <- list(); index <- 0L
  for (p in 0:max_order) for (q in 0:max_order) {
    index <- index + 1L
    label <- paste0("ARMA(", p, ",", q, ")")
    messages <- character()
    fit <- tryCatch(withCallingHandlers(
      arima(y, order = c(p, 0L, q), include.mean = TRUE, method = "ML",
            optim.control = list(maxit = 2000)),
      warning = function(w) {
        messages <<- c(messages, conditionMessage(w))
        invokeRestart("muffleWarning")
      }), error = function(e) {
        messages <<- c(messages, conditionMessage(e)); NULL
      })
    ok <- !is.null(fit) && fit$code == 0L && is.finite(as.numeric(logLik(fit)))
    if (ok) fits[[label]] <- fit
    records[[index]] <- data.frame(model = label, p = p, q = q,
      observations = if (ok) nobs(fit) else NA_integer_,
      parameters = if (ok) attr(logLik(fit), "df") else NA_integer_,
      AIC = if (ok) AIC(fit) else NA_real_, BIC = if (ok) BIC(fit) else NA_real_,
      status = if (ok) "converged" else "excluded", notes = paste(unique(messages), collapse = "; "))
  }
  tab <- do.call(rbind, records)
  if (!length(fits)) stop("No model converged; inspect the recorded diagnostics.")
  tab$delta_AIC <- tab$AIC - min(tab$AIC, na.rm = TRUE)
  tab$delta_BIC <- tab$BIC - min(tab$BIC, na.rm = TRUE)
  tab <- tab[order(tab$AIC, na.last = TRUE), ]
  rownames(tab) <- NULL
  list(table = tab, fits = fits)
}

residual_checks <- function(grid, models) {
  do.call(rbind, lapply(models, function(name) {
    row <- grid$table[grid$table$model == name, ]
    fit <- grid$fits[[name]]
    test <- Box.test(residuals(fit), lag = 12L, type = "Ljung-Box", fitdf = row$p + row$q)
    data.frame(model = name, lag = 12L, Ljung_Box = unname(test$statistic),
               df = unname(test$parameter), p_value = test$p.value)
  }))
}
