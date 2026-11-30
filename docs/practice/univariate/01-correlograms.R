# In practice 2.1 -- Can we recognize a process from its correlogram?
source("practice/univariate/helpers.R")
short <- univariate_data("diagnostic-short.csv")
long <- univariate_data("diagnostic-long.csv")
series_name <- "A"  # Change to "B", "C" or "D".

# Before looking: what would suggest an AR model, an MA model or an ARMA model?
plot_diagnostics(short[[series_name]], paste("Series", series_name, "-- 200 observations"))

# Discuss your two candidate specifications before running the next line.
plot_diagnostics(long[[series_name]], paste("Series", series_name, "-- 2000 observations"))
# Which features become clearer? Which uncertainty remains?
