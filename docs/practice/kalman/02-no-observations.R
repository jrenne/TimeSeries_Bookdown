# In practice 9.2 -- No observations, no change?
source("practice/kalman/helpers.R")
d <- kalman_data("missing-observations.csv")
parameters <- kalman_data("missing-parameters.csv")
# The predetermined missing block is observations 41-60 in both series.
result <- missing_results(d,parameters)
print(result[result$time %in% c(40,41,50,60,61),
  c("model","time","filtered_mean","filtered_variance","zero_filled_variance")],digits=4,row.names=FALSE)
plot_missing_means(result)
plot_missing_uncertainty(result)
# NA skips the measurement update; it does NOT skip state prediction.
# The zero-filled comparison deliberately invents measurements. Explain its
# false precision rather than treating it as an alternative missing-data method.
