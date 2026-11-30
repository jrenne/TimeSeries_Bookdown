# In practice 5.4 -- What should we conclude when stationarity tests disagree?
source("practice/nonstationarity/helpers.R")
d <- nonstat_data("us-inflation-rate.csv")
tests <- nonstat_data("test-results.csv")
nulls <- unique(tests[, c("test", "deterministic", "null", "rejection_tail")])
print(nulls, row.names = FALSE)
baseline_tests <- tests[tests$tuning == 4L, ]
print(baseline_tests[, c("series", "test", "deterministic", "statistic", "critical_5pct", "decision_5pct")],
      digits = 4, row.names = FALSE)
old <- par(mfrow = c(2, 1), mar = c(4, 4, 2, 1))
plot(as.Date(d$date), d$inflation, type = "l", xlab = "Date", ylab = "Annualized percent",
     main = "GDP-deflator inflation")
plot(as.Date(d$date), d$rate, type = "l", xlab = "Date", ylab = "Percent per annum",
     main = "Federal funds rate: first month of quarter")
par(old)
# Inspect tests[tuning == 0] and tests[tuning == 8] before writing a conclusion.
# ADF tuning counts lagged differences; PP/KPSS tuning is HAC truncation.
# Optional recomputation requires urca (already in the course environment):
# recomputed <- stationarity_grid(d, tunings = c(0L, 4L, 8L))
# No additional package is needed to read the saved results above.
