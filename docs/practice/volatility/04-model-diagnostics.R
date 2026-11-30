# In practice 7.4 -- Has the fitted model explained the volatility?
source("practice/volatility/helpers.R")
d <- volatility_data("fitted-variances.csv")
parameters <- volatility_data("fit-parameters.csv")
diagnostics <- volatility_diagnostics(d)
print(parameters,digits=4,row.names=FALSE)
print(diagnostics$table,digits=4,row.names=FALSE)
plot_standardized_acfs(diagnostics)
plot_standardized_qq(diagnostics)
plot_return_bands(d)
# Compare models on the SAME dates: the first two return observations are omitted.
# Fits use the whole 1999-2025 sample. These are IN-SAMPLE diagnostics, not
# a real-time forecast exercise or an out-of-sample coverage evaluation.
# ACFs are descriptive; no iid reference bands or unadjusted post-fit p-values.
# Gaussian return bands are not confidence intervals for h or sqrt(h).
# Weak dependence in z^2 does not establish a Gaussian innovation distribution.
