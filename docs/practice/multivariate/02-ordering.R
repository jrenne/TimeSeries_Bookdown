# In practice 3.2 -- Can changing the ordering change the economic story?
source("practice/multivariate/helpers.R")
d <- multivariate_data("us-three-variable.csv")
Y <- as.matrix(d[, c("output_gap", "inflation", "rate")])
fit_ordering <- fit_var(Y, p = 3L)
stopifnot(fit_ordering$radius < 1)
slow_first <- c("output_gap", "inflation", "rate")
rate_first <- c("rate", "output_gap", "inflation")
ordering_curves <- list(policy_irf(fit_ordering, slow_first),
                         policy_irf(fit_ordering, rate_first))
print(c(observations = fit_ordering$n, companion_radius = fit_ordering$radius))
print(as.Date(d$date[range(fit_ordering$rows)]))
plot_policy_comparison(ordering_curves, c("Rate last", "Rate first"))
# Both events raise the rate by 0.25 percentage points (25 basis points) on impact.
# The reduced-form fit is unchanged; only identification changes.
