# In practice 5.2 -- Does an estimated coefficient below one establish stationarity?
source("practice/nonstationarity/helpers.R")
d <- nonstat_data("rw-coefficient-simulations.csv")
coefficient_summary <- rw_summary(d)
print(coefficient_summary, digits = 4, row.names = FALSE)
old <- par(mfrow = c(1, 2), mar = c(4, 4, 2, 1))
for (n in sort(unique(d$sample_size))) {
  hist(d$phi_hat[d$sample_size == n], breaks = 30, col = "grey85", border = "white",
       main = paste("T =", n), xlab = "Estimated AR coefficient")
  abline(v = 1, lwd = 2)
}
par(old)
path <- nonstat_data("rw-first-path.csv")
fitted <- base_adf_regression(path$y)
forecast_comparison <- data.frame(horizon = 0:12,
  fitted_AR = c(tail(path$y, 1), ar1_forecast(fitted$intercept, fitted$phi_hat, tail(path$y, 1))),
  true_RW = rep(tail(path$y, 1), 13))
print(c(phi_hat = fitted$phi_hat, intercept = fitted$intercept))
matplot(forecast_comparison$horizon, forecast_comparison[, c("fitted_AR", "true_RW")],
        type = "l", lty = 1:2, col = c("black", "grey45"), lwd = 2,
        xlab = "Forecast horizon", ylab = "Conditional point forecast")
legend("topleft", c("Fitted AR with intercept", "True driftless RW"),
       lty = 1:2, col = c("black", "grey45"), lwd = 2, bty = "n", cex = .8)
# All generating coefficients are one. The ordinary Student reference shown
# in the saved Monte Carlo table is intentionally invalid at that boundary.
