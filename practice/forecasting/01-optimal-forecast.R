# In practice 4.1 -- What makes a forecast optimal?
source("practice/forecasting/helpers.R")
d <- forecast_data("growth-scenarios.csv")
loss_table <- scenario_scores(d$growth)
print(loss_table, digits = 4, row.names = FALSE)
hist(d$growth, breaks = 40, col = "grey88", border = "white",
     main = "Simulated conditional growth scenarios", xlab = "Annual log growth (%)")
abline(v = loss_table$forecast, lty = 1:2, lwd = 2, col = c("black", "grey45"))
legend("topleft", loss_table$candidate, lty = 1:2, lwd = 2,
       col = c("black", "grey45"), bty = "n")
# These are draws from one predictive distribution, not a historical time series.
# Which forecast is preferable under each loss? What is the role of the left tail?
