# In practice 4.4 -- Can we declare a winner?
source("practice/forecasting/helpers.R")
records <- forecast_data("backtest-records.csv")
eligible <- records[records$protocol == "B", ]
overall_scores <- score_forecasts(eligible)
print(overall_scores, digits = 4, row.names = FALSE)
subperiod_scores <- do.call(rbind, lapply(list(1971:1995, 1996:2020), function(years) {
  out <- score_forecasts(eligible[eligible$target_year %in% years, ])
  out$period <- paste(range(years), collapse = "-")
  out
}))
print(subperiod_scores, digits = 4, row.names = FALSE)

loss_series <- loss_difference(records, horizon = 2L)
old <- par(mfrow = c(2, 1), mar = c(4, 4, 2, 1))
plot(loss_series$target_year, loss_series$difference, type = "l", lwd = 2,
     xlab = "Target year", ylab = "Squared-loss difference", main = "AR(1) minus ARMA(2,2)")
abline(h = 0, col = "grey60")
acf(loss_series$difference, lag.max = 12, main = "Loss-difference ACF", ci.col = "grey50")
par(old)
dm_table <- do.call(rbind, lapply(c(1L, 4L, 8L), function(q) dm_diagnostic(loss_series$difference, q)))
print(dm_table, digits = 4, row.names = FALSE)
cat("Interpretation condition: AR(1) is nested in ARMA(2,2). These normal-reference p-values\n",
    "are diagnostics only; ordinary DM calibration is not established for this comparison.\n",
    "A dependence correction does not resolve nesting or model-selection issues.\n", sep = "")
# Positive loss differences favor model B (ARMA); negative ones favor model A (AR).
# Compare RMSE and MAE without assuming a different ranking must occur.
