# In practice 9.3 -- Have we estimated potential GDP?
source("practice/kalman/helpers.R")
d <- kalman_data("us-real-gdp.csv")
settings <- kalman_data("gdp-settings.csv")
# Before running: predict which setting gives the smoother slope.
result <- gdp_results(d,settings)
plot_gdp_sensitivity(d,result)
chosen_dates <- c("2009-01-01","2020-04-01","2025-04-01")
selected <- result[result$date %in% chosen_dates,
  c("model","date","observed_log_index","smoothed_level","smoothed_slope","deviation")]
print(selected,digits=4,row.names=FALSE)
# Settings are fixed sensitivity choices, NOT estimated or validated parameters.
# The observed-minus-trend residual is measurement noise in this model,
# not an independently identified persistent business cycle or output gap.
# Full-sample smoothing and the revised GDP snapshot are retrospective.
