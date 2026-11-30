# Run from the course root or the extracted folder containing 'practice'.
volatility_data <- function(file) {
  path <- file.path("practice", "volatility", "data", file)
  if(!file.exists(path)) stop("Open the folder containing 'practice' as your R working directory.")
  read.csv(path,stringsAsFactors=FALSE,check.names=FALSE)
}

arch_lm <- function(u,lags=2L) {
  stopifnot(length(u)>lags+2L,all(is.finite(u)),lags>=1L)
  frame <- embed(u^2,lags+1L)
  fit <- lm(frame[,1]~frame[,-1,drop=FALSE])
  statistic <- nobs(fit)*summary(fit)$r.squared
  data.frame(lags=lags,N=nobs(fit),LM=statistic,
             asymptotic_p=pchisq(statistic,df=lags,lower.tail=FALSE))
}

return_acfs <- function(u) {
  old <- par(mfrow=c(3,1),mar=c(3.5,4,3,1),mgp=c(2,.6,0));on.exit(par(old))
  series <- list(Returns=u,`Absolute returns`=abs(u),`Squared returns`=u^2)
  correlations <- lapply(series,function(x) as.numeric(acf(x,lag.max=20,plot=FALSE)$acf)[-1])
  limits <- range(c(0,unlist(correlations)))
  for(kind in names(correlations)) {
    plot(1:20,correlations[[kind]],type="h",ylim=limits,main=kind,
         ylab="Sample ACF",xlab="Observation lag");abline(h=0,col="grey60")
  }
}

plot_squared_proxy <- function(d) {
  old <- par(mfrow=c(1,2),mar=c(4,4,3,1));on.exit(par(old))
  rows <- 1:300
  matplot(d$time[rows],d[rows,c("u_squared","h")],type="l",lty=c(1,2),
    col=c("grey65","black"),xlab="Observation index",ylab="Variance units",
    main="First 300 observations")
  legend("topright",c("Realized u^2","Known conditional h"),lty=1:2,
         col=c("grey65","black"),bty="n",cex=.8)
  plot(d$h,d$u_squared,log="xy",pch=16,cex=.35,col="grey55",
    xlab="Known conditional variance h (log scale)",ylab="Realized u^2 (log scale)",
    main="All 2,000 observations")
  abline(a=0,b=1,lty=2)
}

variance_forecast <- function(kappa,alpha,delta,h0=4,horizon=80L) {
  stopifnot(kappa>0,alpha>=0,delta>=0,alpha+delta<1,h0>0)
  out <- numeric(horizon+1L);out[1] <- h0
  for(j in seq_len(horizon)) out[j+1L] <- kappa+(alpha+delta)*out[j]
  data.frame(horizon=0:horizon,expected_variance=out)
}

persistence_summary <- function(parameters) {
  data.frame(model=parameters$model,persistence=parameters$alpha+parameters$delta,
    unconditional_variance=parameters$kappa/(1-parameters$alpha-parameters$delta),
    half_life=log(.5)/log(parameters$alpha+parameters$delta))
}

volatility_diagnostics <- function(d) {
  common <- is.finite(d$h_arch2)&is.finite(d$h_garch11)
  z <- data.frame(date=d$date[common],r=d$return[common],
    ARCH2=d$return[common]/sqrt(d$h_arch2[common]),
    GARCH11=d$return[common]/sqrt(d$h_garch11[common]))
  cutoff <- qnorm(.975)
  table <- do.call(rbind,lapply(c("ARCH2","GARCH11"),function(name) {
    a <- z[[name]]
    data.frame(model=name,N=length(a),mean_z=mean(a),mean_z_squared=mean(a^2),
      squared_acf1=as.numeric(acf(a^2,lag.max=1,plot=FALSE)$acf[2]),
      lower_exceedances=sum(a < -cutoff),upper_exceedances=sum(a > cutoff),
      empirical_coverage=mean(abs(a)<=cutoff),
      sample_kurtosis=mean((a-mean(a))^4)/mean((a-mean(a))^2)^2)
  }))
  list(z=z,table=table,common=common)
}

plot_standardized_acfs <- function(result) {
  old <- par(mfrow=c(2,2),mar=c(4,4,4,1),mgp=c(2.3,.7,0));on.exit(par(old))
  series <- list(`ARCH2 -- z`=result$z$ARCH2,`GARCH11 -- z`=result$z$GARCH11,
                 `ARCH2 -- z squared`=result$z$ARCH2^2,`GARCH11 -- z squared`=result$z$GARCH11^2)
  correlations <- lapply(series,function(x) as.numeric(acf(x,lag.max=20,plot=FALSE)$acf)[-1])
  limits <- range(c(0,unlist(correlations)))
  for(name in names(correlations)) {
    plot(1:20,correlations[[name]],type="h",ylim=limits,main=name,
         xlab="Observation lag",ylab="Sample ACF");abline(h=0,col="grey60")
  }
}

plot_standardized_qq <- function(result) {
  old <- par(mfrow=c(1,2),mar=c(4,4,3,1));on.exit(par(old))
  for(name in c("ARCH2","GARCH11")) {
    qqnorm(result$z[[name]],main=paste(name,"standardized residuals"),pch=16,cex=.35,col="grey50")
    abline(0,1,lty=2)
  }
}

plot_return_bands <- function(d) {
  rows <- d$date>="2007-01-01" & d$date<="2009-12-31"
  sub <- d[rows,]; dates <- as.Date(sub$date)
  old <- par(mfrow=c(2,1),mar=c(4,4,3,1),mgp=c(2.3,.7,0));on.exit(par(old))
  for(name in c("h_arch2","h_garch11")) {
    band <- qnorm(.975)*sqrt(sub[[name]])
    plot(dates,sub$return,type="l",col="grey55",xlab="Date",ylab="Return (percent)",
      main=paste(if(name=="h_arch2")"ARCH(2)" else "GARCH(1,1)","-- in-sample Gaussian bands"),
      ylim=range(c(sub$return,band,-band),na.rm=TRUE))
    lines(dates,band,lty=2);lines(dates,-band,lty=2)
  }
}
