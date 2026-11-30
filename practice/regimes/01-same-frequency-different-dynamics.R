# In practice 8.1 -- Same regime frequencies, same dynamics?
source("practice/regimes/helpers.R")
transitions <- regime_data("transition-matrices.csv")
paths <- regime_data("regime-paths.csv")
# Before running: predict which chain creates longer low-state episodes.
summary_table <- chain_summary(transitions,paths)
print(summary_table,digits=4,row.names=FALSE)
plot_chains(paths)
# State 1 has the lower mean. Grey points mark its known simulated observations.
# Empirical frequencies need not equal stationary weights in a finite sample.
# Completed-spell means omit the window's first and last spells (censoring).
