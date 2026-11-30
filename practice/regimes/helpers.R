# Run from the course root or the extracted folder containing 'practice'.
regime_data <- function(file) {
  path <- file.path("practice","regimes","data",file)
  if(!file.exists(path)) stop("Open the folder containing 'practice' as your R working directory.")
  read.csv(path,stringsAsFactors=FALSE,check.names=FALSE)
}

model_parameters <- function(d) {
  d <- d[order(d$state),]
  list(c=d$intercept,phi=d$phi,sigma=d$sigma,P=as.matrix(d[,c("p_to1","p_to2")]),
       prior=d$prior,y0=d$initial_y[1])
}

chain_summary <- function(transitions,paths) {
  do.call(rbind,lapply(unique(transitions$model),function(name) {
    p <- transitions[transitions$model==name,];P <- as.matrix(p[order(p$state),c("p_to1","p_to2")])
    q <- c(P[2,1],P[1,2])/sum(c(P[2,1],P[1,2]))
    state <- paths$state[paths$model==name];spells <- rle(state)
    # The first and last observed spells are censored by the observation window.
    keep <- if(length(spells$lengths)>2)2:(length(spells$lengths)-1L) else integer()
    data.frame(model=name,state=1:2,stationary_weight=q,expected_duration=1/(1-diag(P)),
      sample_fraction=sapply(1:2,function(j)mean(state==j)),
      completed_spell_mean=sapply(1:2,function(j)mean(spells$lengths[keep][spells$values[keep]==j])))
  }))
}

plot_chains <- function(d) {
  old <- par(mfrow=c(3,1),mar=c(4,4,3,1),mgp=c(2.3,.7,0));on.exit(par(old))
  for(name in unique(d$model)) {
    z <- head(d[d$model==name,],180)
    mat <- ifelse(z$state==1,"grey60","black")
    plot(z$time,z$y,type="l",xlab="Observation index",ylab="Illustrative growth",main=name)
    points(z$time[z$state==1],z$y[z$state==1],pch=16,col="grey60",cex=.5)
  }
  grid <- seq(-2.5,3,length.out=500)
  density <- .25*dnorm(grid,-.6,.5)+.75*dnorm(grid,.8,.5)
  plot(grid,density,type="l",lwd=2,xlab="Illustrative growth",ylab="Density",main="Same theoretical one-date density")
}

# Fixed-parameter Hamilton filter and exact two-state backward smoother.
regime_filter <- function(y,p) {
  n <- length(y);K <- length(p$c);lag <- c(p$y0,head(y,-1))
  predicted <- filtered <- matrix(0,n,K);increments <- numeric(n)
  for(t in seq_len(n)) {
    a <- if(t==1L)p$prior else as.vector(t(p$P)%*%filtered[t-1L,])
    predicted[t,] <- a
    logweights <- log(a)+dnorm(y[t],p$c+p$phi*lag[t],p$sigma,log=TRUE)
    shift <- max(logweights);weights <- exp(logweights-shift)
    increments[t] <- shift+log(sum(weights));filtered[t,] <- weights/sum(weights)
  }
  smoothed <- filtered
  if(n>1) for(t in (n-1L):1L) {
    ratio <- smoothed[t+1L,]/predicted[t+1L,]
    a <- filtered[t,]*as.vector(p$P%*%ratio)
    smoothed[t,] <- a/sum(a)
  }
  list(predicted=predicted,filtered=filtered,smoothed=smoothed,loglik=sum(increments))
}

reveal_table <- function(d,p,focus,extra=c(0L,2L,5L,10L)) {
  do.call(rbind,lapply(extra,function(k) {
    cutoff <- min(nrow(d),focus+k)
    f <- regime_filter(d$y[1:cutoff],p)
    data.frame(focus=focus,observations_through=cutoff,
      predicted_low=f$predicted[focus,1],filtered_low=f$filtered[focus,1],
      historical_posterior_low=f$smoothed[focus,1])
  }))
}

plot_reveal <- function(d,p,focus,cutoff=focus) {
  sub <- d[1:cutoff,];f <- regime_filter(sub$y,p)
  old <- par(mfrow=c(2,1),mar=c(4,4,3,1),mgp=c(2.3,.7,0));on.exit(par(old))
  plot(sub$time,sub$y,type="l",xlab="Observation index",ylab="Illustrative growth",main=paste("Observations revealed through",cutoff))
  abline(v=focus,lty=3);abline(h=0,col="grey65")
  matplot(sub$time,cbind(f$filtered[,1],f$smoothed[,1]),type="l",ylim=c(0,1),lty=1:2,
    col=c("black","grey45"),xlab="Observation index",ylab="Low-state probability",main="Fixed-parameter inference")
  abline(v=focus,lty=3)
  legend("topleft",c("Filtered","Smoothed"),lty=1:2,col=c("black","grey45"),bty="o",bg="white",box.col="white",cex=.8)
}

audit_probabilities <- function(d,chosen_date="1974-01-01") {
  z <- d[d$date==chosen_date,];stopifnot(nrow(z)==1)
  data.frame(type=c("Filtered","Smoothed"),probability=c(z$filtered_low,z$smoothed_low),
    observation_sample_end=c(z$filtered_observations_end,z$smoothed_observations_end),
    parameter_sample_end=z$parameter_sample_end,transformation_sample_end=z$transformation_sample_end)
}

plot_gnp_audit <- function(growth,probabilities,chosen_date="1974-01-01") {
  old <- par(mfrow=c(2,1),mar=c(4,4,3,1),mgp=c(2.3,.7,0));on.exit(par(old))
  plot(as.Date(growth$date),growth$adjusted_growth,type="l",xlab="Quarter label",ylab="Adjusted GNP growth (%)",main="Historical teaching reconstruction")
  abline(v=as.numeric(as.Date(chosen_date)),lty=3)
  matplot(as.Date(probabilities$date),probabilities[,c("filtered_low","smoothed_low")],type="l",lty=1:2,col=c("black","grey45"),
    ylim=c(0,1),xlab="Quarter label",ylab="Low-growth probability",main="Full-sample fitted parameters and transformations")
  abline(v=as.numeric(as.Date(chosen_date)),lty=3)
  legend("topright",c("Filtered","Smoothed"),lty=1:2,col=c("black","grey45"),bty="n")
}

forecast_moments <- function(last_y,prob,p,horizon=12L) {
  a <- prob;b <- last_y*a;d <- last_y^2*a
  rows <- vector("list",horizon)
  for(h in seq_len(horizon)) {
    a_new <- as.vector(t(p$P)%*%a);b_lag <- as.vector(t(p$P)%*%b);d_lag <- as.vector(t(p$P)%*%d)
    b <- p$c*a_new+p$phi*b_lag
    d <- (p$c^2+p$sigma^2)*a_new+2*p$c*p$phi*b_lag+p$phi^2*d_lag
    a <- a_new
    rows[[h]] <- data.frame(horizon=h,mean=sum(b),variance=sum(d)-sum(b)^2,probability_low=a[1])
  }
  do.call(rbind,rows)
}

one_step_mixture <- function(last_y,prob,p) {
  weight <- as.vector(t(p$P)%*%prob);mu <- p$c+p$phi*last_y
  mean <- sum(weight*mu);within <- sum(weight*p$sigma^2);between <- sum(weight*(mu-mean)^2)
  cdf <- function(x)sum(weight*pnorm(x,mu,p$sigma))
  quantiles <- sapply(c(.025,.975),function(q)uniroot(function(x)cdf(x)-q,
     interval=c(min(mu)-12*max(p$sigma),max(mu)+12*max(p$sigma)),tol=1e-11)$root)
  list(weight=weight,mu=mu,mean=mean,within=within,between=between,variance=within+between,
       lower=quantiles[1],upper=quantiles[2])
}

fixed_regime_forecast <- function(last_y,state,p,horizon=12L) {
  mean <- last_y;variance <- 0;rows <- vector("list",horizon)
  for(h in seq_len(horizon)) {
    mean <- p$c[state]+p$phi[state]*mean
    variance <- p$phi[state]^2*variance+p$sigma[state]^2
    rows[[h]] <- data.frame(horizon=h,mean=mean,variance=variance,
                           lower=mean-qnorm(.975)*sqrt(variance),upper=mean+qnorm(.975)*sqrt(variance))
  }
  do.call(rbind,rows)
}

plot_mixture_density <- function(one,p,fixed_state) {
  x <- seq(min(one$mu)-4*max(p$sigma),max(one$mu)+4*max(p$sigma),length.out=600)
  mixture <- as.vector(vapply(1:2,function(j)dnorm(x,one$mu[j],p$sigma[j]),numeric(length(x)))%*%one$weight)
  frozen <- dnorm(x,one$mu[fixed_state],p$sigma[fixed_state])
  plot(x,mixture,type="l",lwd=2,ylim=range(c(0,mixture,frozen)),xlab="Next observation",ylab="Predictive density",main="Regime uncertainty versus a frozen state")
  lines(x,frozen,lty=2,col="grey45",lwd=2)
  legend("topleft",c("Integrated mixture","Single state, no switches"),lty=1:2,
         col=c("black","grey45"),bty="n",cex=.8)
}

plot_forecast_comparison <- function(moments,draws,fixed) {
  interval <- t(apply(draws,2,quantile,probs=c(.025,.975)))
  h <- moments$horizon
  plot(h,moments$mean,type="n",ylim=range(interval,fixed$lower,fixed$upper),
       xlab="Forecast horizon",ylab="Illustrative growth",main="Pointwise 95% prediction intervals")
  polygon(c(h,rev(h)),c(interval[,1],rev(interval[,2])),col="grey90",border=NA)
  lines(h,moments$mean,lwd=2);lines(h,fixed$mean,lty=2,col="grey40",lwd=2)
  lines(h,fixed$lower,lty=3,col="grey40");lines(h,fixed$upper,lty=3,col="grey40")
  legend("bottomright",c("Integrated: exact mean / simulated interval","Frozen state: Gaussian mean / interval"),
         lty=1:2,col=c("black","grey40"),bty="n",cex=.8)
}
