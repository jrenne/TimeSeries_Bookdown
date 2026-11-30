# In practice 1.1 -- What does an average describe?
source("practice/basics/helpers.R")
d <- practice_data("us-macro.csv")
d$date <- as.Date(d$date)
series <- list("Real GDP (billions of chained 2017 dollars)" = d$real_gdp,
               "Quarterly GDP growth (%, not annualized)" = d$growth,
               "Federal debt / GDP (%)" = d$debt_gdp)

# A fixed descriptive split, chosen before looking at the results.
split_date <- as.Date("2000-01-01")
old_par <- par(mfrow = c(3, 1), mar = c(3, 4, 2, 1))
for (label in names(series)) {
  y <- series[[label]]
  plot(d$date, y, type = "l", xlab = "", ylab = "", main = label)
  abline(h = mean(y), lty = 2, col = "grey40")
  abline(v = as.numeric(split_date), lty = 3, col = "grey60")
}
par(old_par)

# Predict which averages are most sensitive to the observation window.
period <- ifelse(d$date < split_date, "Before 2000", "From 2000")
averages <- data.frame(series = names(series),
                 full_sample = vapply(series, mean, numeric(1)),
                 before_2000 = vapply(series, function(y) mean(y[period == "Before 2000"]), numeric(1)),
                 from_2000 = vapply(series, function(y) mean(y[period == "From 2000"]), numeric(1)),
                 row.names = NULL)
print(averages)
# Explore: choose a different split and explain why you chose it.
# These descriptive comparisons are not formal stationarity tests.
