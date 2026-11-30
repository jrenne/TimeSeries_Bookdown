# In practice 6.3 -- Does a good level regression establish cointegration?
source("practice/cointegration/helpers.R")
d <- cointeg_data("regression-pairs.csv")
result <- pair_regressions(d)
print(result$table,digits=4,row.names=FALSE)
plot_pairs(d,result)
po <- cointeg_data("po-test-results.csv")
simulated_tests <- po[po$dataset %in% c("A","B"),]
print(simulated_tests[,c("dataset","bandwidth_rule","truncation_lag","statistic",
                        "critical_5pct","p_value_display","decision_5pct")],row.names=FALSE)
# H0 is NO cointegration; negative enough Z-alpha statistics reject it.
# The test regresses y on x WITH an intercept and WITHOUT a trend.
# Its reference accounts for estimation of the level relation.
# An ordinary unit-root test's critical values do not do so.
# Optional, needs tseries: po_results(d[d$pair=="A",],"A")
# A visual residual pattern or one non-rejection is not a proof.
