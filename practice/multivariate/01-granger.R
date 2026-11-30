# In practice 3.1 -- Does Granger causality mean economic causality?
source("practice/multivariate/helpers.R")
d <- multivariate_data("granger-system.csv")
fit_granger <- fit_var(d[, c("y1", "y2")], p = 2L)
granger_results <- rbind(granger_test(fit_granger, "y1", "y2"),
                         granger_test(fit_granger, "y2", "y1"))
print(granger_results, digits = 4, row.names = FALSE)
print(c(companion_radius = fit_granger$radius))
print(cov2cor(fit_granger$Omega))
old <- par(mfrow = c(2, 1), mar = c(3, 4, 2, 1))
plot(d$observation, d$y1, type = "l", xlab = "Observation", ylab = "y1")
plot(d$observation, d$y2, type = "l", xlab = "Observation", ylab = "y2")
par(old)
# What do the lag restrictions test? What does residual correlation tell you?
# The generator and its structural responses are revealed with the later analysis.
