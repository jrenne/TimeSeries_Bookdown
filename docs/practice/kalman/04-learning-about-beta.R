# In practice 9.4 -- When does an observation teach us about beta?
source("practice/kalman/helpers.R")
cases <- kalman_data("beta-update-cases.csv")
# Same predicted beta, variance and innovation: change only x.
update_table <- beta_updates(cases)
print(update_table,digits=4,row.names=FALSE)
d <- kalman_data("beta-observations.csv")
parameters <- kalman_data("beta-parameters.csv")
result <- beta_results(d,parameters)
plot_beta_learning(result)
print(result[result$time %in% c(40,41,50,51,120,121,130,131),
  c("time","x","gain","predicted_variance","filtered_variance")],digits=4,row.names=FALSE)
# At x=0 the measurement update supplies no beta information, but transition
# variance q still increases uncertainty relative to the previous filtered date.
# Negative gain for x<0 is coherent; posterior precision depends on x squared.
# The regressor is exogenous by construction; this is a statistical exposure model.
