# Run from the course root or the extracted folder containing 'practice'.
forecast_data <- function(file) {
  path <- file.path("practice", "forecasting", "data", file)
  if (!file.exists(path)) stop("Open the folder containing 'practice' as your R working directory.")
  read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
}

scenario_scores <- function(growth) {
  candidates <- c(Mean = mean(growth), Median = median(growth))
  data.frame(candidate = names(candidates), forecast = unname(candidates),
             squared_loss = vapply(candidates, function(f) mean((growth - f)^2), numeric(1)),
             absolute_loss = vapply(candidates, function(f) mean(abs(growth - f)), numeric(1)),
             row.names = NULL)
}

forecast_nw_lrv <- function(x, q = 4L) {
  stopifnot(all(is.finite(x)), q >= 0L, q == as.integer(q), q < length(x))
  n <- length(x); z <- x - mean(x)
  result <- sum(z^2) / n
  if (q > 0L) for (j in 1:q) {
    result <- result + 2 * (1 - j / (q + 1)) * sum(z[(j + 1):n] * z[1:(n - j)]) / n
  }
  result
}

checked_arima <- function(y, order, fixed = NULL) {
  notes <- character()
  fit <- withCallingHandlers(
    arima(y, order = order, method = "ML", include.mean = TRUE,
          fixed = fixed, transform.pars = is.null(fixed),
          optim.control = list(maxit = 2000)),
    warning = function(w) {notes <<- c(notes, conditionMessage(w)); invokeRestart("muffleWarning")})
  if (fit$code != 0L || !all(is.finite(coef(fit)))) stop("An ARMA fit failed; inspect this origin before scoring it.")
  attr(fit, "fit_notes") <- paste(unique(notes), collapse = "; ")
  fit
}

interval_demo <- function(d, origin = 2010L, horizon = 5L) {
  train <- d[d$year <= origin, ]
  stopifnot(tail(train$year, 1) == origin)
  fit <- checked_arima(train$growth, c(1L, 0L, 0L))
  predicted <- predict(fit, n.ahead = horizon)
  years <- origin + seq_len(horizon)
  actual <- d$growth[match(years, d$year)]
  mean_se <- sqrt(forecast_nw_lrv(train$growth, 4L) / nrow(train))
  result <- data.frame(origin = origin, horizon = seq_len(horizon), year = years,
    forecast = as.numeric(predicted$pred), se = as.numeric(predicted$se),
    lower = as.numeric(predicted$pred - qnorm(.975) * predicted$se),
    upper = as.numeric(predicted$pred + qnorm(.975) * predicted$se), actual = actual)
  list(train = train, fit = fit, forecasts = result,
       mean = mean(train$growth), mean_se = mean_se,
       mean_interval = mean(train$growth) + c(-1, 1) * qnorm(.975) * mean_se)
}

plot_interval_demo <- function(out, reveal_actuals = FALSE) {
  f <- out$forecasts
  old <- par(mfrow = c(2, 1), mar = c(4, 4, 2, 1)); on.exit(par(old))
  history <- tail(out$train, 25L)
  plot(history$year, history$growth, type = "l", xlim = range(history$year, f$year),
       ylim = range(history$growth, f$lower, f$upper, if (reveal_actuals) f$actual),
       xlab = "Year", ylab = "Annual log growth (%)", main = "Future annual growth: plug-in 95% prediction intervals")
  polygon(c(f$year, rev(f$year)), c(f$lower, rev(f$upper)), col = "grey88", border = NA)
  lines(f$year, f$forecast, lwd = 2); points(f$year, f$forecast, pch = 19)
  abline(v = f$origin[1], lty = 3, col = "grey50")
  if (reveal_actuals) {
    lines(f$year, f$actual, lty = 2, lwd = 2)
    legend("bottomleft", c("Forecast", "Realization"), lty = c(1, 2), bty = "n", cex = .8)
  }
  plot(1, out$mean, xlim = c(.5, 1.5), ylim = range(out$mean_interval, f$lower, f$upper),
       xaxt = "n", pch = 19, xlab = "", ylab = "Annual log growth (%)",
       main = "Constant population mean: approximate 95% confidence interval")
  segments(1, out$mean_interval[1], 1, out$mean_interval[2], lwd = 2)
  axis(1, at = 1, labels = "Historical mean through the forecast origin")
}

fit_small_var <- function(y) {
  y <- as.matrix(y)
  X <- cbind(intercept = 1, y[-nrow(y), , drop = FALSE])
  qr.coef(qr(X), y[-1, , drop = FALSE])
}

predict_small_var <- function(coefficients, last, horizon) {
  values <- matrix(NA_real_, horizon, length(last))
  state <- last
  for (h in seq_len(horizon)) {
    state <- as.numeric(c(1, state) %*% coefficients)
    values[h, ] <- state
  }
  values
}

fit_forecast_models <- function(d) {
  list(mean = mean(d$growth),
       ar = checked_arima(d$growth, c(1L, 0L, 0L)),
       arma = checked_arima(d$growth, c(2L, 0L, 2L)),
       var = fit_small_var(d[, c("growth", "inflation")]))
}

forecast_at_origin <- function(d, origin_index, horizon = 2L, full_parameters = NULL) {
  # Only this prefix is used for estimation/filtering in protocol B.
  train <- d[seq_len(origin_index), ]
  if (is.null(full_parameters)) {
    fits <- fit_forecast_models(train)
    ar <- fits$ar; arma <- fits$arma
  } else {
    fits <- full_parameters
    # Protocol A filters the observed prefix using coefficients estimated on the full file.
    # It does not pass future observations to the state filter at this origin.
    ar <- checked_arima(train$growth, c(1L, 0L, 0L), fixed = coef(fits$ar))
    arma <- checked_arima(train$growth, c(2L, 0L, 2L), fixed = coef(fits$arma))
  }
  predictions <- cbind(Mean = rep(fits$mean, horizon),
    `AR(1)` = as.numeric(predict(ar, n.ahead = horizon)$pred),
    `ARMA(2,2)` = as.numeric(predict(arma, n.ahead = horizon)$pred),
    `VAR(1)` = predict_small_var(fits$var,
       unname(as.numeric(tail(train[, c("growth", "inflation")], 1))), horizon)[, 1])
  stopifnot(all(is.finite(predictions)))
  list(predictions = predictions,
       notes = c(Mean = "", `AR(1)` = attr(ar, "fit_notes"),
                 `ARMA(2,2)` = attr(arma, "fit_notes"), `VAR(1)` = ""))
}

make_backtest <- function(d, targets = 1971:2020, horizons = c(1L, 2L)) {
  stopifnot(all(diff(d$year) == 1L), all(is.finite(as.matrix(d[-1]))))
  full <- fit_forecast_models(d)
  origins <- sort(unique(as.vector(outer(targets, horizons, `-`))))
  output <- list(); index <- 0L
  for (year in origins) {
    origin <- match(year, d$year)
    if (is.na(origin)) stop("Missing forecast origin")
    a <- forecast_at_origin(d, origin, max(horizons), full_parameters = full)
    b <- forecast_at_origin(d, origin, max(horizons))
    for (h in horizons) if ((year + h) %in% targets) {
      actual <- d$growth[match(year + h, d$year)]
      for (protocol in c("A", "B")) {
        forecasts <- if (protocol == "A") a else b
        for (model in colnames(forecasts$predictions)) {
          index <- index + 1L
          predicted <- forecasts$predictions[h, model]
          output[[index]] <- data.frame(protocol = protocol, model = model,
            origin_year = year, target_year = year + h, horizon = h,
            parameter_end_year = if (protocol == "A") max(d$year) else year,
            actual = actual, forecast = predicted, error = actual - predicted,
            fit_notes = unname(forecasts$notes[model]))
        }
      }
    }
  }
  records <- do.call(rbind, output)
  rownames(records) <- NULL
  records[order(records$protocol, records$model, records$horizon, records$target_year), ]
}

score_forecasts <- function(records) {
  groups <- split(records, list(records$protocol, records$model, records$horizon), drop = TRUE)
  result <- do.call(rbind, lapply(groups, function(d) data.frame(
    protocol = d$protocol[1], model = d$model[1], horizon = d$horizon[1], n = nrow(d),
    MSE = mean(d$error^2), RMSE = sqrt(mean(d$error^2)), MAE = mean(abs(d$error)))))
  rownames(result) <- NULL
  result[order(result$protocol, result$horizon, result$RMSE), ]
}

loss_difference <- function(records, horizon = 2L, model_a = "AR(1)", model_b = "ARMA(2,2)", loss = "squared") {
  a <- records[records$protocol == "B" & records$horizon == horizon & records$model == model_a, ]
  b <- records[records$protocol == "B" & records$horizon == horizon & records$model == model_b, ]
  a <- a[order(a$target_year), ]; b <- b[order(b$target_year), ]
  stopifnot(nrow(a) == nrow(b), identical(a$target_year, b$target_year),
            identical(a$origin_year, b$origin_year))
  costs <- switch(loss, squared = function(e) e^2, absolute = abs, stop("Unknown loss"))
  data.frame(target_year = a$target_year, difference = costs(a$error) - costs(b$error))
}

dm_diagnostic <- function(difference, q = 4L) {
  n <- length(difference); lrv <- forecast_nw_lrv(difference, q)
  if (!is.finite(lrv) || lrv <= 0) stop("A positive long-run variance estimate is required.")
  statistic <- sqrt(n) * mean(difference) / sqrt(lrv)
  data.frame(n = n, mean_loss_difference = mean(difference), bandwidth = q,
    illustrative_DM = statistic, illustrative_normal_p = 2 * pnorm(-abs(statistic)))
}


plot_protocol_scores <- function(scores) {
  models <- c("Mean", "AR(1)", "ARMA(2,2)", "VAR(1)")
  old <- par(mfrow = c(2, 1), mar = c(4, 7, 2, 1)); on.exit(par(old))
  for (h in c(1L, 2L)) {
    values <- rbind(
      scores$RMSE[match(paste("A", models, h), paste(scores$protocol, scores$model, scores$horizon))],
      scores$RMSE[match(paste("B", models, h), paste(scores$protocol, scores$model, scores$horizon))])
    barplot(values, beside = TRUE, horiz = TRUE, names.arg = models, las = 1,
            col = c("grey35", "grey75"), border = NA, xlim = c(0, max(values) * 1.25),
            main = paste("Horizon:", h, "year(s)"), xlab = "RMSE (annual percentage log points)")
    legend("bottomright", c("Protocol A", "Protocol B"), fill = c("grey35", "grey75"),
           bty = "n", cex = .8)
  }
}
