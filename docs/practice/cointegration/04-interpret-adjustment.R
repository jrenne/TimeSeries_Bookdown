# In practice 6.4 -- What does this estimated adjustment actually tell us?
source("practice/cointegration/helpers.R")
d <- cointeg_data("us-inflation-rate.csv")
ecm <- fit_us_ecm(d)
print(coef(ecm$level))
adjustment_table <- do.call(rbind,lapply(names(ecm$fits),function(name) {
  f <- ecm$fits[[name]]
  data.frame(equation=name,coefficient_on_z=unname(coef(f)["z_lag"]))
}))
print(adjustment_table,row.names=FALSE)
chosen_date <- "2008-10-01"
selected_contributions <- ecm$contributions[ecm$contributions$date==chosen_date,]
print(selected_contributions,digits=4,row.names=FALSE)
plot_contributions(ecm$contributions,chosen_date)
# In-sample decomposition using full-sample coefficients, NOT a real-time forecast.
# fitted = intercept + error_correction + short_run; actual = fitted + residual.
# z = rate - fitted_intercept - fitted_slope * observed inflation.
# A positive z is a gap relative to an ESTIMATED relation, not a structural shock.
# Observed inflation is not expected inflation; Fisher causality does not follow.
# Optional sign reversal: fit_us_ecm(d, reverse_z=TRUE).
