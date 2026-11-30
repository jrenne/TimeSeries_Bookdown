# In practice 6.1 -- Can short-run and long-run comovements have opposite signs?
source("practice/cointegration/helpers.R")
d <- cointeg_data("comovement-paths.csv")
# Before running: predict the signs at horizons 1, 4 and 20 quarters.
correlation_table <- horizon_correlations(d)
print(correlation_table,digits=4,row.names=FALSE)
plot_comovement(d)
# These are overlapping changes. No independence-based p-value is supplied.
# Explain what a correlation of quarterly changes leaves out.
