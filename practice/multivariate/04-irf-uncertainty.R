# In practice 3.4 -- How much should we trust this impulse response?
source("practice/multivariate/helpers.R")
d <- multivariate_data("us-three-variable.csv")
Y <- as.matrix(d[, c("output_gap", "inflation", "rate")])
ordering <- c("output_gap", "inflation", "rate")
# Same response dates for VAR(3) and VAR(4), holding four initial rows fixed.
uncertainty_fits <- list(fit_var(Y, p = 3L, first = 5L), fit_var(Y, p = 4L, first = 5L))

# First discuss the point estimates, before running the bootstrap section.
plot_policy_comparison(lapply(uncertainty_fits, policy_irf, ordering = ordering),
                       c("VAR(3)", "VAR(4)"))

# Whole centered residual vectors are resampled; every VAR and identification is refitted.
# 399 draws are a classroom illustration. Increase to 999 or more as an extension.
uncertainty_results <- lapply(seq_along(uncertainty_fits), function(i) {
  bootstrap_policy(uncertainty_fits[[i]], ordering, replications = 399L, seed = 3303L + i)
})
plot_bootstrap_bands(uncertainty_results, c("VAR(3)", "VAR(4)"))
bootstrap_summary <- do.call(rbind, lapply(seq_along(uncertainty_results), function(i) {
  out <- uncertainty_results[[i]]
  data.frame(lags = out$fit$p, observations = out$fit$n,
             replications = out$replications, companion_radius = out$fit$radius,
             unstable_bootstrap_fraction = out$unstable_fraction)
}))
print(bootstrap_summary, digits = 4, row.names = FALSE)

# Inspect output-gap responses at horizons chosen before looking at the bands.
reported_horizons <- c(0L, 4L, 8L, 12L, 20L)
uncertainty_table <- do.call(rbind, lapply(seq_along(uncertainty_results), function(i) {
  out <- uncertainty_results[[i]]; j <- reported_horizons + 1L
  data.frame(lags = out$fit$p, horizon = reported_horizons,
             estimate = out$point["output_gap", j],
             lower = out$lower[1, j], upper = out$upper[1, j])
}))
print(uncertainty_table, digits = 4, row.names = FALSE)
# These are pointwise 95% percentile intervals, conditional on the identification.
# Finite-horizon draws are retained even if their fitted VAR is unstable; the fraction
# is reported rather than silently truncating the bootstrap distribution.
