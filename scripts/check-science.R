# Reproducible numerical checks for the scientifically revised course.
# No instructor answers or exercise solution keys belong in this script.
source("R/companion-packages.R")
use_companion_packages()
near <- function(a,b,tol=1e-9) stopifnot(max(abs(a-b)) < tol)

# Noncommuting VAR matrices: recursive IRFs must agree with companion powers.
A1 <- matrix(c(.3,-.2,.4,.25),2)
A2 <- matrix(c(.05,.03,-.08,.04),2)
B <- matrix(c(1,.2,.3,.8),2)
F <- rbind(cbind(A1,A2),cbind(diag(2),matrix(0,2,2)))
J <- cbind(diag(2),matrix(0,2,2))
responses <- list(B)
for(h in 1:15) responses[[h+1]] <- A1%*%responses[[h]] +
  if(h>1) A2%*%responses[[h-1]] else matrix(0,2,2)
Fk <- diag(4)
for(h in 0:15){near(responses[[h+1]],J%*%Fk%*%t(J)%*%B);Fk<-Fk%*%F}
# The IdSS B interface must use the same PLUS moving-average convention.
M <- matrix(c(-.4,1,0,.5),2)
model <- list(c=c(0,0),Phi=array(A1,c(2,2,1)),Theta=M,B=B)
for(j in 1:2){
 impulse <- diag(2)[,j]
 ans <- IdSS::simul.VARMA(model,nb.sim=4,Y0=c(0,0),eta0=impulse,indic.IRF=1)$Y
 near(ans[,1],B%*%impulse)
 near(ans[,2],(A1%*%B+M%*%B)%*%impulse)
}
# Lyapunov solution verifies the orientation of asymmetric lag covariances.
Omega <- B%*%t(B)
V <- matrix(solve(diag(16)-kronecker(F,F),as.vector(t(J)%*%Omega%*%J)),4)
G1 <- J%*%F%*%V%*%t(J)
stopifnot(max(abs(G1-t(G1))) > .01)
near(V[1:2,3:4],G1)
near(V[3:4,1:2],t(G1))
# Exact cumulative effects and long-run zero restriction.
S <- solve(diag(2)-A1-A2)
near(S,J%*%solve(diag(4)-F)%*%t(J))
C <- t(chol(S%*%Omega%*%t(S)))[,2:1]
impact <- solve(S,C)
near(impact%*%t(impact),Omega);near((S%*%impact)[1,1],0)
# Horizon-H FEVD accounts for H innovations and shares sum to one.
for(H in c(1,2,8)){
 pieces <- Reduce(`+`,lapply(responses[1:H],function(x)x^2))
 near(rowSums(pieces/rowSums(pieces)),c(1,1))
}
# ARCH/GARCH parameterization: independent direct variance recursion.
x <- c(.1,-.7,.3,.2,-.4,.9,.6)
theta <- c(.8,.12,.6)
h <- IdSS::compute.garch(theta,x,1,1)$h
expected <- rep(NA_real_,length(x)); previous <- .8*(1-.6)/(1-.12-.6)
for(t in 2:length(x)){
 expected[t] <- .8*(1-.6)+.12*x[t-1]^2+.6*previous
 previous <- expected[t]
}
near(h[-1],expected[-1])
near(IdSS::compute.garch(theta,x,1,1)$logf,
     -sum(dnorm(x[-1],sd=sqrt(expected[-1]),log=TRUE)))
# Finite second moment need not give a finite fourth moment.
stopifnot(.8<1,3*.8^2>1)
# Integrated-regressor limits: detrended cumulative residuals match KPSS bridge.
set.seed(20261127)
n <- 12000; errors <- rnorm(n); r <- (1:n)/n; W <- cumsum(errors)/sqrt(n)
bridge <- W+(2*r-3*r^2)*tail(W,1)+6*r*(r-1)*mean(W)
projection <- cumsum(residuals(lm(errors~r)))/sqrt(n)
near(bridge,projection,tol=3e-4)
stopifnot(mean(bridge^2)>0)
cat("Scientific regression checks passed: VAR/VARMA signs, covariance orientation, cumulative effects, FEVD, volatility recursion, KPSS bridge.\n")

# Yule--Walker coefficients defined by indices work at small and higher orders.
# Cross-check against the independent state-covariance (Lyapunov) calculation.
for(phi in list(.65,c(.45,-.2),c(.4,-.15,.08))){
  p <- length(phi); sigma2 <- 1.7
  extend <- function(j) if(j>=1 && j<=p) phi[j] else 0
  H <- matrix(0,p+1,p+1)
  for(j in 0:p){
    H[j+1,1] <- extend(j)
    for(k in 1:p) H[j+1,k+1] <- extend(j-k)+extend(j+k)
  }
  gamma <- solve(diag(p+1)-H,c(sigma2,rep(0,p)))
  A <- rbind(phi,if(p>1)cbind(diag(p-1),0))
  if(p==1) A <- matrix(phi,1,1)
  noise <- matrix(0,p,p);noise[1,1] <- sigma2
  V <- matrix(solve(diag(p*p)-kronecker(A,A),as.vector(noise)),p,p)
  Ak <- diag(p)
  for(j in 0:p){near(gamma[j+1],(Ak%*%V)[1,1]);Ak <- Ak%*%A}
  near(gamma/gamma[1],as.numeric(stats::ARMAacf(ar=phi,lag.max=p)))
}
# Beveridge--Nelson identity, including the date-zero transitory component.
H0 <- matrix(c(1,.2,0,.8),2)
H1 <- matrix(c(.3,.1,-.2,.4),2)
H2 <- matrix(c(.1,-.1,.05,.2),2)
G0 <- -H1-H2;G1 <- -H2;long <- H0+H1+H2
set.seed(20261128)
eps <- matrix(rnorm(2*24),2,24) # dates -1,0,...,22
u <- function(t) G0%*%eps[,t+2]+G1%*%eps[,t+1]
y0 <- c(4,-2);mu <- c(.1,-.05);y <- y0;total <- c(0,0)
for(t in 1:20){
  y <- y+mu+H0%*%eps[,t+2]+H1%*%eps[,t+1]+H2%*%eps[,t]
  total <- total+eps[,t+2]
  near(y,y0+t*mu+long%*%total+u(t)-u(0))
}
stopifnot(sum(u(0)^2)>.01)
# JST's aggregate real GDP must combine real per-capita GDP and population.
env <- new.env(parent=baseenv());utils::data("JST",package="IdSS",envir=env)
d <- subset(env$JST,iso=="CHE")
stopifnot(all(diff(d$year)==1),all(is.finite(d$rgdpmad*d$pop)),
          all(d$rgdpmad>0),all(d$pop>0))
growth <- diff(log(d$rgdpmad*d$pop))
near(growth,diff(log(d$rgdpmad))+diff(log(d$pop)))
stopifnot(max(abs(growth-diff(log(d$gdp))))>.01)
cat("Additional checks passed: indexed Yule--Walker system, initial-condition decomposition, real-GDP construction.\n")
