# In practice 5.1 -- Should we detrend or difference?
source("practice/nonstationarity/helpers.R")
d <- nonstat_data("trend-paths.csv")
plot_transformations(d)
# Predict what a one-time innovation would do in each process.
# Do sample residuals fluctuating around zero establish stationarity?
# The underlying mechanisms and counterfactual shock responses are revealed later.
