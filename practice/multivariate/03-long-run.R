# In practice 3.3 -- Did we discover that demand has no long-run effect?
source("practice/multivariate/helpers.R")
d <- multivariate_data("bq-reconstruction.csv")
Y <- as.matrix(d[, c("gnp_growth", "unemployment_gap")])
# Condition on the first eight observations for BOTH choices of p.
bq_fits <- list(fit_var(Y, p = 4L, first = 9L), fit_var(Y, p = 8L, first = 9L))
bq_results <- lapply(bq_fits, bq_irfs, horizon = 40L)
bq_checks <- do.call(rbind, lapply(seq_along(bq_fits), function(i) {
  fit <- bq_fits[[i]]; out <- bq_results[[i]]
  data.frame(lags = fit$p, observations = fit$n, companion_radius = fit$radius,
    imposed_demand_limit = out$long[1, 1], supply_limit = out$long[1, 2],
    covariance_error = max(abs(out$B %*% t(out$B) - fit$Omega)))
}))
print(bq_checks, digits = 5, row.names = FALSE)
old <- par(mfrow = c(2, 2), mar = c(4, 4, 2, 1))
for (shock in 1:2) for (variable in 1:2) {
  curves <- sapply(bq_results, function(x) {
    if (variable == 1L) x$gnp_level[shock, ] else x$unemployment[shock, ]
  })
  matplot(0:40, curves, type = "l", lty = 1:2, col = c("black", "grey45"), lwd = 2,
          xlab = "Quarters after impact",
          ylab = if (variable == 1L) "100 x log response" else "Percentage points",
          main = paste(c("Demand", "Supply")[shock], c("GNP", "unemployment")[variable], sep = " -- "))
  abline(h = 0, col = "grey70")
  legend("topright", c("VAR(4)", "VAR(8)"), lty = 1:2, col = c("black", "grey45"), bty = "n", cex = .7)
}
par(old)
# The exact infinite-horizon restriction is in 'imposed_demand_limit'.
# A finite-horizon cumulative response need not already equal that limit.
