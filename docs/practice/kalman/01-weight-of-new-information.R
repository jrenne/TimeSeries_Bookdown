# In practice 9.1 -- How much should this new observation change our estimate?
source("practice/kalman/helpers.R")
scenarios <- kalman_data("update-scenarios.csv")
# Before running: rank the weights and identify cases with identical precision.
updates <- single_update(scenarios)
print(cbind(scenarios,updates[,-1]),digits=4,row.names=FALSE)
plot_update_sensitivity()
# predicted_variance is for alpha[t] BEFORE seeing y[t], already after transition.
# A larger innovation changes the mean revision but not the Gaussian covariance
# update when predicted variance, loading and measurement variance are fixed.
