# In practice 5.3 -- Can independent series produce a convincing regression?
source("practice/nonstationarity/helpers.R")
d <- nonstat_data("independent-walks.csv")
level_report <- regression_report(d$x, d$y)
difference_report <- regression_report(diff(d$x), diff(d$y))
regression_table <- rbind(Levels = level_report$table, Differences = difference_report$table)
print(regression_table, digits = 4)
old <- par(mfrow = c(2, 2), mar = c(4, 4, 2, 1))
matplot(d$time, cbind(d$x, d$y), type = "l", lty = 1:2, col = c("black", "grey45"),
        xlab = "Time index", ylab = "Level", main = "Independent random walks")
plot(d$x, d$y, xlab = "x", ylab = "y", main = "Level regression")
abline(level_report$fit, lwd = 2)
acf(residuals(level_report$fit), main = "Level residual ACF", ci.col = "grey50")
plot(diff(d$x), diff(d$y), xlab = "Change in x", ylab = "Change in y", main = "Difference regression")
abline(difference_report$fit, lwd = 2)
par(old)
simulations <- nonstat_data("spurious-simulations.csv")
spurious_rates <- spurious_summary(simulations)
print(spurious_rates, digits = 4, row.names = FALSE)
# Optional new realizations: simulate_spurious(replications = 200L).
# Differencing is appropriate for this known independent-walk example;
# it is not a universal instruction to discard all relationships in levels.
