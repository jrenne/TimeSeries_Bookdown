# In practice 8.3 -- Was this recession probability available at the time?
source("practice/regimes/helpers.R")
growth <- regime_data("gnp-growth.csv")
probabilities <- regime_data("gnp-probabilities.csv")
chosen_date <- "1974-01-01"
# Audit the claim: 'The model had already detected the recession at this date.'
audit <- audit_probabilities(probabilities,chosen_date)
print(audit,digits=4,row.names=FALSE)
plot_gnp_audit(growth,probabilities,chosen_date)
# date labels a quarter; it is NOT the publication date of that growth release.
# Examine observation, parameter and transformation sample ends separately.
# Low relative growth in this transformed GNP series is not an observed recession.
