# Teaching routines for Chapter 9; base R only.
# Timing: alpha_t = c_t + F_t alpha_(t-1) + eta_t; y_t = d_t + Z_t alpha_t + eps_t.
# a0 and P0 describe alpha_0, BEFORE the first transition. Missing values are NA.

kf_sym <- function(x) (x+t(x))/2
kf_matrix_at <- function(x,t) if(length(dim(x))==3L) x[,,t,drop=FALSE][,,1] else x
kf_offset <- function(x,n,k) {
  if(is.null(x)) return(matrix(0,n,k))
  if(is.null(dim(x)) && length(x)==k && all(is.finite(x))) return(matrix(rep(x,each=n),n,k))
  if(is.matrix(x) && identical(dim(x),c(n,k)) && all(is.finite(x))) return(x)
  stop('An offset must be a vector of the appropriate dimension or an n-by-k matrix')
}
kf_psd <- function(x) {
  all(is.finite(x)) && max(abs(x-t(x)))<1e-9*(1+max(abs(x))) &&
    min(eigen(kf_sym(x),symmetric=TRUE,only.values=TRUE)$values)>= -1e-9*(1+max(abs(x)))
}

# Gaussian filtering, observed-component likelihood and RTS smoothing.
# Z, F, Q and R are constant matrices, or arrays with time as third dimension.
# The smoother requires positive-definite one-step state prediction covariances.
kf_filter <- function(y,Z,F,Q,R,a0,P0,d=NULL,c=NULL,smooth=TRUE) {
  if(is.null(dim(y))) y <- matrix(y,ncol=1L)
  if(!is.matrix(y) || !is.numeric(y) || !nrow(y) || any(is.infinite(y)))
    stop('y must be a nonempty numeric matrix or vector, with NA for missing data')
  n <- nrow(y); p <- ncol(y); m <- length(a0)
  if(!m || any(!is.finite(a0)) || !is.matrix(P0) ||
     !identical(dim(P0),c(m,m)) || !kf_psd(P0)) stop('Invalid prior')
  dims <- list(Z=c(p,m),F=c(m,m),Q=c(m,m),R=c(p,p))
  matrices <- list(Z=Z,F=F,Q=Q,R=R)
  for(name in names(matrices)) {
    x <- matrices[[name]]; dx <- dim(x)
    if(!length(dx) || !length(dx)%in%c(2L,3L) ||
       !identical(dx[1:2],dims[[name]]) ||
       (length(dx)==3L && dx[3]!=n) || any(!is.finite(x)))
      stop('Invalid dimensions or values in ',name)
    if(name%in%c('Q','R')) for(t in seq_len(if(length(dx)==3L)n else 1L))
      if(!kf_psd(matrix(kf_matrix_at(x,t),dx[1],dx[2]))) stop(name,' must be positive semidefinite')
  }
  d <- kf_offset(d,n,p); c <- kf_offset(c,n,m)
  predicted <- filtered <- matrix(NA_real_,n,m)
  pred_cov <- filt_cov <- array(NA_real_,c(m,m,n))
  innovation <- matrix(NA_real_,n,p); innovation_cov <- vector('list',n)
  increments <- numeric(n); observed <- rowSums(!is.na(y))
  previous_a <- as.numeric(a0); previous_P <- P0
  for(t in seq_len(n)) {
    Ft <- matrix(kf_matrix_at(F,t),m,m); Qt <- matrix(kf_matrix_at(Q,t),m,m)
    Zt <- matrix(kf_matrix_at(Z,t),p,m); Rt <- matrix(kf_matrix_at(R,t),p,p)
    a <- as.vector(c[t,]+Ft%*%previous_a)
    V <- kf_sym(Ft%*%previous_P%*%t(Ft)+Qt)
    predicted[t,] <- a;pred_cov[,,t] <- V
    keep <- which(!is.na(y[t,]))
    if(length(keep)) {
      Zo <- Zt[keep,,drop=FALSE]; Ro <- Rt[keep,keep,drop=FALSE]
      v <- y[t,keep]-d[t,keep]-as.vector(Zo%*%a)
      S <- kf_sym(Zo%*%V%*%t(Zo)+Ro)
      U <- tryCatch(chol(S),error=function(e) stop('Singular observation innovation covariance at t=',t))
      solve_S <- function(b) backsolve(U,forwardsolve(t(U),b))
      K <- t(solve_S(Zo%*%V))
      a <- as.vector(a+K%*%v)
      A <- diag(m)-K%*%Zo
      V <- kf_sym(A%*%V%*%t(A)+K%*%Ro%*%t(K)) # Joseph form
      innovation[t,keep] <- v;innovation_cov[[t]] <- S
      increments[t] <- -.5*(length(keep)*log(2*pi)+2*sum(log(diag(U)))+
                               sum(v*solve_S(v)))
    }
    filtered[t,] <- a;filt_cov[,,t] <- V
    previous_a <- a;previous_P <- V
  }
  result <- list(predicted=predicted,filtered=filtered,pred_cov=pred_cov,
    filt_cov=filt_cov,innovation=innovation,innovation_cov=innovation_cov,
    loglik=sum(increments),increments=increments,observed=observed,
    y=y,Z=Z,F=F,Q=Q,R=R,a0=a0,P0=P0,d=d,c=c)
  if(smooth) {
    smoothed <- filtered;smooth_cov <- filt_cov
    if(n>1L) for(t in (n-1L):1L) {
      Ft <- matrix(kf_matrix_at(F,t+1L),m,m)
      V <- matrix(pred_cov[,,t+1L],m,m)
      U <- tryCatch(chol(V),error=function(e) stop('RTS requires nonsingular state prediction covariance'))
      B <- matrix(filt_cov[,,t],m,m)%*%t(Ft)
      J <- t(backsolve(U,forwardsolve(t(U),t(B))))
      smoothed[t,] <- filtered[t,]+as.vector(J%*%(smoothed[t+1L,]-predicted[t+1L,]))
      smooth_cov[,,t] <- kf_sym(matrix(filt_cov[,,t],m,m)+
        J%*%(matrix(smooth_cov[,,t+1L],m,m)-V)%*%t(J))
    }
    result$smoothed <- smoothed;result$smooth_cov <- smooth_cov
  }
  result
}

# Stationary state covariance for spectral radius(F)<1, including singular Q.
kf_stationary_cov <- function(F,Q) {
  m <- nrow(F)
  if(!is.matrix(F) || !identical(dim(F),c(m,m)) ||
     !is.matrix(Q) || !identical(dim(Q),c(m,m)) || !kf_psd(Q) ||
     any(!is.finite(F)) || max(Mod(eigen(F,only.values=TRUE)$values))>=1)
    stop('A stable square transition and compatible positive semidefinite Q are required')
  kf_sym(matrix(solve(diag(m*m)-kronecker(F,F),as.vector(Q)),m,m))
}

# Forecasts for constant matrices or explicitly supplied future arrays.
# These are observation forecasts, so their covariance includes R.
kf_forecast <- function(a,P,Z,F,Q,R,horizon=12L,d=NULL,c=NULL) {
  if(length(horizon)!=1L || !is.finite(horizon) || horizon<1 || horizon!=as.integer(horizon))
    stop('horizon must be a positive integer')
  p <- dim(Z)[1]; m <- length(a)
  f <- kf_filter(matrix(NA_real_,horizon,p),Z,F,Q,R,a,P,d,c,smooth=FALSE)
  mean <- matrix(0,horizon,p);covariance <- array(0,c(p,p,horizon))
  for(t in seq_len(horizon)) {
    Zt <- matrix(kf_matrix_at(Z,t),p,m);Rt <- matrix(kf_matrix_at(R,t),p,p)
    mean[t,] <- f$d[t,]+as.vector(Zt%*%f$predicted[t,])
    covariance[,,t] <- kf_sym(Zt%*%matrix(f$pred_cov[,,t],m,m)%*%t(Zt)+Rt)
  }
  list(mean=mean,covariance=covariance,state_mean=f$predicted,state_cov=f$pred_cov)
}

# Local-level ML conditional on fixed a0/P0. Positive variance bounds are explicit.
# Both parameters are variances; returns sd as well for convenient reporting.
kf_fit_local_level <- function(y,a0=0,P0=1,variance_floor=1e-6) {
  y <- as.numeric(y)
  if(length(y)<20L || any(!is.finite(y)) || length(a0)!=1L ||
     !is.finite(a0) || length(P0)!=1L || P0<0 || !is.finite(P0) ||
     !is.finite(variance_floor) || variance_floor<=0) stop('Invalid local-level inputs')
  scale <- var(diff(y));upper <- max(100*scale,100*variance_floor)
  objective <- function(par) {
    variance <- exp(par)
    -kf_filter(y,matrix(1),matrix(1),matrix(variance[1]),matrix(variance[2]),
               a0,matrix(P0),smooth=FALSE)$loglik
  }
  starts <- list(c(.1,.5),c(.5,.1),c(.25,.25))
  fits <- lapply(starts,function(x) optim(log(pmax(variance_floor,scale*x)),objective,
    method='L-BFGS-B',lower=rep(log(variance_floor),2),upper=rep(log(upper),2)))
  valid <- which(vapply(fits,function(x)x$convergence==0,logical(1)))
  if(!length(valid)) stop('Local-level optimization did not converge')
  best <- fits[[valid[which.min(vapply(fits[valid],function(x)x$value,numeric(1)))]]]
  v <- exp(best$par)
  f <- kf_filter(y,matrix(1),matrix(1),matrix(v[1]),matrix(v[2]),a0,matrix(P0))
  f$variance <- setNames(v,c('State','Measurement'));f$sd <- sqrt(f$variance)
  f$converged <- TRUE;f$boundary <- any(v<=variance_floor*(1+1e-4) | v>=upper*(1-1e-4))
  f$variance_floor <- variance_floor;f$variance_upper <- upper
  f
}
