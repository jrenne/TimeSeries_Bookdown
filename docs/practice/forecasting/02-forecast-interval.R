# In practice 4.2 -- What does this forecast interval tell us?
source("practice/forecasting/helpers.R")
d <- forecast_data("swiss-growth-inflation.csv")
interval_result <- interval_demo(d, origin = 2010L, horizon = 5L)
plot_interval_demo(interval_result, reveal_actuals = FALSE)
print(interval_result$forecasts[, c("origin", "horizon", "year", "forecast", "se", "lower", "upper")],
      digits = 4, row.names = FALSE)
print(c(mean = interval_result$mean, lower = interval_result$mean_interval[1], upper = interval_result$mean_interval[2]))
# After discussing the two intervals, uncomment to reveal the five realizations:
# plot_interval_demo(interval_result, reveal_actuals = TRUE)
# Plug-in AR(1) prediction intervals omit parameter-estimation uncertainty.
# The mean interval concerns a constant unconditional population mean, not a
# conditional expected future value or the average of five future realizations.
