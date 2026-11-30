# In practice 7.3 -- Same unconditional variance, same volatility dynamics?
source("practice/volatility/helpers.R")
parameters <- volatility_data("persistence-parameters.csv")
saved_paths <- volatility_data("persistence-paths.csv")
summary_table <- persistence_summary(parameters)
print(parameters,row.names=FALSE);print(summary_table,digits=4,row.names=FALSE)
paths <- lapply(seq_len(nrow(parameters)),function(i) {
  p <- parameters[i,]
  variance_forecast(p$kappa,p$alpha,p$delta,h0=4)
})
matplot(paths[[1]]$horizon,cbind(paths[[1]]$expected_variance,paths[[2]]$expected_variance),
  type="l",lty=1:2,col=c("black","grey45"),lwd=2,
  xlab="Horizon (observations)",ylab="Expected conditional variance",
  main="Same long-run variance, same initial h = 4")
abline(h=1,col="grey65",lty=3)
legend("topright",parameters$model,lty=1:2,col=c("black","grey45"),lwd=2,bty="n")
# The standard recursion is h[t] = kappa + alpha*u[t-1]^2 + delta*h[t-1].
# Course notation: kappa = (1-delta)*zeta, not zeta itself.
# Forecasts integrate future squared innovations: persistence is alpha+delta.
# They do not set every future innovation to zero.
# Extension: vary persistence, keeping kappa=(1-alpha-delta)*target_variance.
