# In practice 8.2 -- Was that observation the beginning of a downturn?
source("practice/regimes/helpers.R")
d <- regime_data("reveal-observations.csv")
parameters <- regime_data("reveal-parameters.csv");p <- model_parameters(parameters)
focus <- parameters$focus_time[1]
extra_observations <- 0L
# PAUSE before changing extra_observations to 2, 5, 10 or nrow(d)-focus.
# Predict how later observations could change the assessment of the FOCUS date.
probability_table <- reveal_table(d,p,focus,extra=extra_observations)
print(probability_table,digits=4,row.names=FALSE)
plot_reveal(d,p,focus,cutoff=min(nrow(d),focus+extra_observations))
# Parameters remain KNOWN AND FIXED at every reveal stage.
# At cutoff=focus, the historical posterior equals the filtered probability.
# Future observations alter smoothing, not the original fixed-parameter filter.
