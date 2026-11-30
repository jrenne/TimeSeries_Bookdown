# In practice 7.1 -- Can volatility be predictable when returns are not?
source("practice/volatility/helpers.R")
d <- volatility_data("eurusd-returns.csv")
# Before running: predict which of the three ACFs will show more persistence.
return_acfs(d$return)
arch_tests <- do.call(rbind,lapply(c(2L,5L,10L),function(m) arch_lm(d$return,m)))
print(arch_tests,digits=4,row.names=FALSE)
# Zero conditional mean is maintained, as in the chapter's illustration.
# ARCH LM uses N=T-m, an intercept and the centered R-squared.
# The chi-square reference needs the maintained mean, moment and null conditions.
# Small return autocorrelation does not establish independence.
