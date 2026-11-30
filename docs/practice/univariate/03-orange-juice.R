# In practice 2.3 -- Does a cold winter permanently raise orange-juice prices?
source("practice/univariate/helpers.R")
d <- univariate_data("frozen-juice.csv")

# Before fitting: distinguish the response of price growth from that of the price level.
# Both models are estimated by conditional OLS on exactly the same dates.
weather_fits <- fit_weather_models(d)
weather <- weather_responses(weather_fits, horizon = 24L)
print(data.frame(model = c("Distributed lag (r=3)", "ARX (p=3, r=1)"),
                 observations = c(nobs(weather_fits$distributed_lag), nobs(weather_fits$arx))))
print(range(weather_fits$frame$date))
compare_response_plots(weather$horizon, as.matrix(weather[, c("dl_growth", "arx_growth")]),
  as.matrix(weather[, c("dl_price_pct", "arx_price_pct")]),
  c("Distributed lag", "ARX"), "Months after weather change",
  "Price growth response (pp)", "Real price response (%)")
print(weather[c(1, 2, 4, 13, 25), ], digits = 4, row.names = FALSE)

# One extra freezing-degree-day at t=0; weather at later dates is held fixed.
# Try horizon = 60 to examine the tail. Discuss stability and exogeneity.
