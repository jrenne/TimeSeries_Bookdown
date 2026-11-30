# In practice 4.3 -- Are these forecasts really out of sample?
source("practice/forecasting/helpers.R")
d <- forecast_data("swiss-growth-inflation.csv")
records <- forecast_data("backtest-records.csv")
audit <- unique(records[, c("protocol", "origin_year", "parameter_end_year")])
print(audit[audit$origin_year %in% c(1969, 1970, 1990, 2018, 2019), ], row.names = FALSE)
protocol_scores <- score_forecasts(records)
print(protocol_scores, digits = 4, row.names = FALSE)
plot_protocol_scores(protocol_scores)

# Both protocols filter/condition on observations through the stated origin.
# Inspect when their parameters were estimated. Which score describes a usable rule?
# Optional: reproduce the complete records from the data and supplied procedures:
# regenerated <- make_backtest(d, targets = 1971:2020, horizons = c(1L, 2L))
# This uses revised historical data, not release-vintage data available in real time.
