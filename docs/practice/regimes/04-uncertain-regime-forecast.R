# In practice 8.4 -- What uncertainty disappears when we choose just one regime?
source("practice/regimes/helpers.R")
parameters <- regime_data("forecast-parameters.csv");p <- model_parameters(parameters)
prob <- parameters$current_probability;last_y <- parameters$last_y[1]
draws <- as.matrix(regime_data("forecast-draws.csv")[,-1])
fixed_state <- which.max(prob)
one <- one_step_mixture(last_y,prob,p)
moments <- forecast_moments(last_y,prob,p,horizon=ncol(draws))
fixed <- fixed_regime_forecast(last_y,fixed_state,p,horizon=ncol(draws))
one_step_table <- data.frame(method=c("Integrated regimes","Most likely state frozen"),
  mean=c(one$mean,fixed$mean[1]),within_variance=c(one$within,p$sigma[fixed_state]^2),
  between_variance=c(one$between,0),variance=c(one$variance,fixed$variance[1]),
  lower=c(one$lower,fixed$lower[1]),upper=c(one$upper,fixed$upper[1]))
print(data.frame(state=1:2,current_probability=prob,next_probability=one$weight),row.names=FALSE)
print(one_step_table,digits=4,row.names=FALSE)
plot_mixture_density(one,p,fixed_state)
plot_forecast_comparison(moments,draws,fixed)
# The integrated forecast uses P' times CURRENT FILTERED probabilities.
# Frozen-state predictions impose certainty AND suppress future switches.
# One-step mixture quantiles use its exact CDF, not mean +/-1.96 sd.
# The multi-step shaded band uses saved simulated quantiles (Monte Carlo error).
# Bands are pointwise, not simultaneous; parameter uncertainty is omitted.
