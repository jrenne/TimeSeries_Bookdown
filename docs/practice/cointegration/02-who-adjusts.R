# In practice 6.2 -- Who corrects the disequilibrium?
source("practice/cointegration/helpers.R")
M <- matrix(c(.5,.2,.5,.8),nrow=2)
# Before running: z = y1-y2 starts at 2. Predict both next changes and next z.
path <- conditional_paths(M,initial=c(2,0))
print(path,digits=4,row.names=FALSE)
reference <- cointeg_data("conditional-paths.csv")
matplot(path$horizon,path[,c("y1","y2","z")],type="l",lty=1:3,
        col=c("black","grey45","grey65"),lwd=2,
        xlab="Horizon",ylab="Conditional mean",main="Zero future mean innovations")
legend("topright",c("y1","y2","z = y1-y2"),lty=1:3,
       col=c("black","grey45","grey65"),lwd=2,bty="n")
adjustment <- c(-.5,.2); z0 <- 2
normalizations <- data.frame(equation=c("y1","y2"),
  coefficient_on_z=adjustment,contribution=adjustment*z0,
  coefficient_on_minus_z=-adjustment,contribution_reversed=(-adjustment)*(-z0))
print(normalizations,row.names=FALSE)
# Extension: let y2 remain unchanged in conditional mean.
one_adjusts <- conditional_paths(matrix(c(.5,0,.5,1),2),initial=c(2,0))
# Does the gap still close? Does changing its sign change either y trajectory?
# A negative coefficient in one equation alone does not establish stability.
