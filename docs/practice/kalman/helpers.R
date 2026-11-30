# Run from the course root or the extracted folder containing 'practice'.
kalman_data <- function(file) {
  path <- file.path("practice","kalman","data",file)
  if(!file.exists(path))stop("Open the folder containing 'practice' as your R working directory.")
  read.csv(path,stringsAsFactors=FALSE,check.names=FALSE)
}

single_update <- function(d) {
  innovation <- d$observation-d$predicted_mean
  gain <- d$predicted_variance/(d$predicted_variance+d$measurement_variance)
  data.frame(scenario=d$scenario,innovation=innovation,gain=gain,
    posterior_mean=d$predicted_mean+gain*innovation,
    posterior_variance=d$predicted_variance*d$measurement_variance/(d$predicted_variance+d$measurement_variance))
}

plot_update_sensitivity <- function() {
  old <- par(mfrow=c(1,2),mar=c(4.5,4,3,1),mgp=c(2.5,.7,0));on.exit(par(old))
  r <- seq(.1,10,length.out=200)
  plot(r,1/(1+r),type="l",lwd=2,ylim=c(0,1),xlab="Measurement variance r",ylab="Kalman gain",
       main="Predicted variance held at one")
  y <- seq(-6,6,length.out=200);noise <- c(.25,1,4)
  matplot(y,outer(y,1/(1+noise)),type="l",lty=1:3,col=c("black","grey40","grey65"),
    xlab="New observation y",ylab="Updated state mean",main="Predicted a = 0, V = 1")
  legend("topleft",paste("r =",noise),lty=1:3,col=c("black","grey40","grey65"),bty="n",cex=.8)
}

# One observed coordinate, one or more state coordinates. Fixed F/Q/R;
# Z is either a constant row or an n-by-m path of exogenous loadings.
# P0 belongs to the state BEFORE the first transition.
practice_filter <- function(y,F,Q,R,a0,P0,Z=NULL) {
  n <- length(y);m <- length(a0)
  F <- matrix(F,m,m);Q <- matrix(Q,m,m);P <- matrix(P0,m,m)
  if(is.null(Z))Z <- matrix(1,n,m)
  if(nrow(Z)==1L)Z <- Z[rep(1L,n),,drop=FALSE]
  stopifnot(nrow(Z)==n,ncol(Z)==m,R>0,all(is.finite(Z)))
  predicted <- filtered <- matrix(NA_real_,n,m)
  pred_cov <- filt_cov <- array(NA_real_,c(m,m,n));gain <- matrix(0,n,m)
  increments <- numeric(n);previous <- a0
  symmetric <- function(M)(M+t(M))/2
  for(t in seq_len(n)) {
    a <- as.vector(F%*%previous);V <- symmetric(F%*%P%*%t(F)+Q)
    predicted[t,] <- a;pred_cov[,,t] <- V
    if(!is.na(y[t])) {
      z <- Z[t,,drop=FALSE];S <- as.numeric(z%*%V%*%t(z)+R)
      K <- V%*%t(z)/S;innovation <- y[t]-sum(z*a)
      a <- a+as.vector(K)*innovation
      A <- diag(m)-K%*%z
      V <- symmetric(A%*%V%*%t(A)+R*tcrossprod(K))
      gain[t,] <- K
      increments[t] <- dnorm(innovation,sd=sqrt(S),log=TRUE)
    }
    filtered[t,] <- a;filt_cov[,,t] <- V;previous <- a;P <- V
  }
  smoothed <- filtered;smooth_cov <- filt_cov
  if(n>1L)for(t in (n-1L):1L) {
    J <- matrix(filt_cov[,,t],m,m)%*%t(F)%*%solve(matrix(pred_cov[,,t+1L],m,m))
    smoothed[t,] <- filtered[t,]+as.vector(J%*%(smoothed[t+1L,]-predicted[t+1L,]))
    smooth_cov[,,t] <- symmetric(matrix(filt_cov[,,t],m,m)+
      J%*%(matrix(smooth_cov[,,t+1L],m,m)-matrix(pred_cov[,,t+1L],m,m))%*%t(J))
  }
  list(predicted=predicted,filtered=filtered,smoothed=smoothed,pred_cov=pred_cov,
       filt_cov=filt_cov,smooth_cov=smooth_cov,gain=gain,increments=increments)
}

missing_results <- function(d,parameters) {
  do.call(rbind,lapply(seq_len(nrow(parameters)),function(i) {
    p <- parameters[i,];z <- d[d$model==p$model,]
    f <- practice_filter(z$y,p$phi,p$q,p$r,p$a0,p$P0)
    wrong_y <- z$y;wrong_y[is.na(wrong_y)] <- 0
    wrong <- practice_filter(wrong_y,p$phi,p$q,p$r,p$a0,p$P0)
    data.frame(model=p$model,time=z$time,y=z$y,predicted_mean=f$predicted[,1],
      filtered_mean=f$filtered[,1],smoothed_mean=f$smoothed[,1],
      predicted_variance=as.numeric(f$pred_cov),filtered_variance=as.numeric(f$filt_cov),
      smoothed_variance=as.numeric(f$smooth_cov),
      zero_filled_mean=wrong$filtered[,1],zero_filled_variance=as.numeric(wrong$filt_cov))
  }))
}

plot_missing_means <- function(result,truth=NULL) {
  old <- par(mfrow=c(2,1),mar=c(4,4,3,1),mgp=c(2.3,.7,0));on.exit(par(old))
  for(name in unique(result$model)) {
    z <- result[result$model==name,]
    values <- c(z$y,z$filtered_mean,z$smoothed_mean)
    if(!is.null(truth))values <- c(values,truth$state[truth$model==name])
    plot(z$time,z$filtered_mean,type="n",ylim=range(values,na.rm=TRUE),
      xlab="Observation index",ylab="Signal / measurement",main=name)
    u <- par("usr");rect(40.5,u[3],60.5,u[4],col="grey94",border=NA)
    points(z$time,z$y,pch=16,cex=.35,col="grey65")
    lines(z$time,z$filtered_mean,lty=2,col="grey40");lines(z$time,z$smoothed_mean)
    legend("topleft",c("Filtered","Smoothed","Observed"),lty=c(2,1,NA),pch=c(NA,NA,16),
      col=c("grey40","black","grey65"),bty="o",bg="white",box.col="white",cex=.8)
    if(!is.null(truth))lines(z$time,truth$state[truth$model==name],lty=3,col="grey50")
  }
}

plot_missing_uncertainty <- function(result) {
  old <- par(mfrow=c(2,1),mar=c(4,4,3,1),mgp=c(2.3,.7,0));on.exit(par(old))
  for(name in unique(result$model)) {
    z <- result[result$model==name,]
    plot(z$time,z$filtered_variance,type="n",ylim=range(0,z$filtered_variance,z$zero_filled_variance),
      xlab="Observation index",ylab="State variance",main=name)
    u <- par("usr");rect(40.5,u[3],60.5,u[4],col="grey94",border=NA)
    lines(z$time,z$filtered_variance,lwd=2)
    lines(z$time,z$zero_filled_variance,lty=2,col="grey45")
    lines(z$time,z$smoothed_variance,lty=3,col="grey65")
    legend("topleft",c("Correct filter","False zero measurements","Smoother"),lty=1:3,
      col=c("black","grey45","grey65"),bty="o",bg="white",box.col="white",cex=.8)
  }
}

gdp_results <- function(d,settings) {
  y <- d$log_index[-1];dates <- d$date[-1]
  F <- matrix(c(1,0,1,1),2);Z <- matrix(c(1,0),1)
  do.call(rbind,lapply(seq_len(nrow(settings)),function(i) {
    p <- settings[i,]
    f <- practice_filter(y,F,diag(c(0,p$q_slope)),p$r,c(0,.7),diag(c(4,.25)),Z)
    data.frame(model=p$model,date=dates,observed_log_index=y,
      filtered_level=f$filtered[,1],smoothed_level=f$smoothed[,1],
      filtered_slope=f$filtered[,2],smoothed_slope=f$smoothed[,2],
      smoothed_level_variance=f$smooth_cov[1,1,],
      deviation=y-f$smoothed[,1])
  }))
}

plot_gdp_sensitivity <- function(d,result) {
  old <- par(mfrow=c(2,1),mar=c(4,4,3,1),mgp=c(2.3,.7,0));on.exit(par(old))
  plot(as.Date(d$date),d$log_index,type="l",xlab="Date",ylab="Log GDP index",main="Observed GDP and statistical trends")
  models <- unique(result$model)
  for(i in seq_along(models)) {
    z <- result[result$model==models[i],];lines(as.Date(z$date),z$smoothed_level,lty=i+1,col=c("grey35","grey65")[i],lwd=2)
  }
  legend("topleft",c("Observed","Flexible","Smoother"),lty=1:3,col=c("black","grey35","grey65"),bty="n",cex=.8)
  z <- result[result$model==models[1],]
  plot(as.Date(z$date),z$deviation,type="n",ylim=range(result$deviation),
       xlab="Date",ylab="Log deviation (pp)",main="Sensitivity of the statistical residual")
  for(i in seq_along(models)) {
    z <- result[result$model==models[i],];lines(as.Date(z$date),z$deviation,lty=i+1,col=c("grey35","grey65")[i])
  }
  abline(h=0,col="grey75");legend("bottomleft",models,lty=2:3,col=c("grey35","grey65"),bty="n",cex=.8)
}

beta_updates <- function(d) {
  K <- d$predicted_variance*d$x/(d$x^2*d$predicted_variance+d$r)
  data.frame(x=d$x,innovation=d$innovation,gain=K,
    posterior_mean=d$predicted_beta+K*d$innovation,
    posterior_variance=1/(1/d$predicted_variance+d$x^2/d$r))
}

beta_results <- function(d,p) {
  f <- practice_filter(d$y,1,p$q,p$r,p$a0,p$P0,matrix(d$x,ncol=1))
  data.frame(time=d$time,x=d$x,y=d$y,predicted_beta=f$predicted[,1],filtered_beta=f$filtered[,1],
    smoothed_beta=f$smoothed[,1],predicted_variance=as.numeric(f$pred_cov),
    filtered_variance=as.numeric(f$filt_cov),smoothed_variance=as.numeric(f$smooth_cov),gain=f$gain[,1])
}

plot_beta_learning <- function(result,truth=NULL) {
  old <- par(mfrow=c(3,1),mar=c(4,4,3,1),mgp=c(2.3,.7,0));on.exit(par(old))
  limits <- range(result$filtered_beta,result$smoothed_beta)
  if(!is.null(truth))limits <- range(limits,truth$beta)
  plot(result$time,result$filtered_beta,type="l",lty=2,col="grey45",ylim=limits,
       xlab="Observation index",ylab="Beta",main="Filtered and smoothed exposure")
  lines(result$time,result$smoothed_beta)
  if(!is.null(truth))lines(truth$time,truth$beta,lty=3,col="grey65")
  legend("topleft",c("Filtered","Smoothed"),lty=c(2,1),col=c("grey45","black"),bty="n",cex=.8)
  plot(result$time,abs(result$x),type="h",xlab="Observation index",ylab="Absolute regressor",main="Exogenous regressor magnitude")
  plot(result$time,sqrt(result$filtered_variance),type="l",xlab="Observation index",ylab="Filtered beta s.d.",main="Uncertainty rises during x = 0 blocks")
}
