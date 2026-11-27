# Teaching implementations for Chapter 8. Base R only; no additional package.
# Convention: P[i,j] = Pr(s_t=j | s_(t-1)=i), so rows sum to one.
# c is a recursion intercept, not an unconditional regime mean.

ms_check_model <- function(c, phi, sigma, P) {
  K <- length(c)
  if (K < 1L || length(phi) != K || length(sigma) != K ||
      !is.matrix(P) || !identical(dim(P),c(K,K)) ||
      any(!is.finite(c(c,phi,sigma,P))) || any(sigma <= 0) ||
      any(P < 0) || max(abs(rowSums(P)-1)) > 1e-10)
    stop("Invalid MS-AR parameters or row-stochastic transition matrix")
  invisible(K)
}

ms_stationary <- function(P) {
  K <- nrow(P)
  A <- t(P)-diag(K); A[K,] <- 1
  b <- c(rep(0,K-1L),1)
  q <- as.vector(solve(A,b))
  if (min(q) < -1e-10) stop("No admissible unique stationary distribution")
  q <- pmax(q,0); q/sum(q)
}

# The prior is Pr(s_1 | y_0). This is a specified conditional initialization.
ms_filter <- function(y, c, phi, sigma, P, y0=0, prior=NULL, smooth=TRUE) {
  K <- ms_check_model(c,phi,sigma,P)
  y <- as.numeric(y); n <- length(y)
  if (!n || any(!is.finite(y)) || length(y0)!=1L || !is.finite(y0))
    stop("Complete finite observations and a scalar y0 are required")
  if (is.null(prior)) prior <- rep(1/K,K)
  if (length(prior)!=K || any(!is.finite(prior)) || any(prior<0) ||
      abs(sum(prior)-1)>1e-10) stop("Invalid initial state probabilities")
  lag <- c(y0,head(y,-1))
  log_density <- vapply(seq_len(K),function(j)
    dnorm(y,c[j]+phi[j]*lag,sigma[j],log=TRUE),numeric(n))
  log_density <- matrix(log_density,n,K)
  predicted <- filtered <- matrix(0,n,K)
  increments <- numeric(n)
  for (t in seq_len(n)) {
    predicted[t,] <- if(t==1L) prior else as.vector(crossprod(P,filtered[t-1,]))
    a <- log(predicted[t,])+log_density[t,]
    shift <- max(a); w <- exp(a-shift); total <- sum(w)
    increments[t] <- shift+log(total)
    filtered[t,] <- w/total
  }
  result <- list(loglik=sum(increments),increments=increments,
                 predicted=predicted,filtered=filtered,y=y,y0=y0,
                 c=c,phi=phi,sigma=sigma,P=P,prior=prior)
  if (smooth) {
    smoothed <- filtered
    transition_counts <- matrix(0,K,K)
    if(n>1L) for(t in (n-1L):1L) {
      ratio <- numeric(K); possible <- predicted[t+1,]>0
      ratio[possible] <- smoothed[t+1,possible]/predicted[t+1,possible]
      pair <- P*outer(filtered[t,],ratio)
      pair <- pair/sum(pair)
      smoothed[t,] <- rowSums(pair)
      transition_counts <- transition_counts+pair
    }
    result$smoothed <- smoothed
    result$transition_counts <- transition_counts
  }
  result
}

ms_simulate <- function(n, c, phi, sigma, P, burn=1000L, y0=0) {
  K <- ms_check_model(c,phi,sigma,P)
  if(length(n)!=1L || n<1 || n!=as.integer(n) || burn<0 || burn!=as.integer(burn))
    stop("n and burn must be admissible integers")
  total <- n+burn
  state <- integer(total); y <- numeric(total)
  current <- sample.int(K,1,prob=ms_stationary(P)); previous <- y0
  for(t in seq_len(total)) {
    if(t>1L) current <- sample.int(K,1,prob=P[current,])
    state[t] <- current
    y[t] <- c[current]+phi[current]*previous+sigma[current]*rnorm(1)
    previous <- y[t]
  }
  take <- burn+seq_len(n)
  list(y=y[take],state=state[take],y0=if(burn>0) y[burn] else y0)
}

# Two-state EM/ECM fit: common AR coefficient, common or switching variance.
# Initialization probabilities stay fixed throughout EM, preserving its likelihood.
# Bounds prevent variance collapse, near-unit-root dynamics and empty regimes.
fit_msar <- function(y, ar=TRUE, switching_variance=FALSE, zero_mean=FALSE,
                     starts=6L, maxit=1000L, tol=1e-8,
                     sd_floor=NULL, probability_floor=.005, phi_bound=.98) {
  y <- as.numeric(y)
  if(length(y)<30 || any(!is.finite(y)) || sd(y)<=0 ||
     starts<1 || starts!=as.integer(starts) || maxit<1 ||
     probability_floor<=0 || probability_floor>=.5 || phi_bound<=0 || phi_bound>=1)
    stop("Invalid data or fitting controls")
  if(zero_mean && ar) stop("The zero-mean teaching specification uses ar=FALSE")
  index <- if(ar) 2:length(y) else seq_along(y)
  obs <- y[index]; n <- length(obs)
  y0 <- if(ar) y[1] else 0
  lag <- if(ar) head(y,-1) else rep(0,n)
  scale <- sd(obs)
  if(is.null(sd_floor)) sd_floor <- .1*scale
  if(length(sd_floor)!=1L || !is.finite(sd_floor) || sd_floor<=0 || sd_floor>=scale)
    stop("sd_floor must be positive and below the sample standard deviation")
  prior <- c(.5,.5)
  candidates <- vector("list",starts)
  persistence <- c(.8,.95,.6,.9,.7,.97)
  for(start in seq_len(starts)) {
    p <- persistence[(start-1L)%%length(persistence)+1L]
    P <- matrix(c(p,1-p,1-p,p),2,2,byrow=TRUE)
    phi <- if(ar) c(0,.3,-.2,.6)[(start-1L)%%4L+1L] else 0
    intercept <- if(zero_mean) c(0,0) else
      as.numeric(quantile(obs,c(.2,.8)))*(1-phi)
    sigma <- if(switching_variance) scale*c(.55,1.5) else rep(scale,2)
    current <- ms_filter(obs,intercept,rep(phi,2),sigma,P,y0,prior)
    history <- current$loglik; converged <- FALSE
    for(iter in seq_len(maxit)) {
      weights <- current$smoothed
      occupancy <- colSums(weights)
      if(min(occupancy)<1e-7) break
      counts <- current$transition_counts
      if(min(rowSums(counts))<1e-10) break
      p11 <- counts[1,1]/sum(counts[1,])
      p22 <- counts[2,2]/sum(counts[2,])
      p11 <- min(1-probability_floor,max(probability_floor,p11))
      p22 <- min(1-probability_floor,max(probability_floor,p22))
      new_P <- matrix(c(p11,1-p11,1-p22,p22),2,2,byrow=TRUE)
      new_phi <- phi; new_c <- intercept
      if(!zero_mean) {
        # Weighted within-regime demeaning profiles out the two intercepts.
        w <- sweep(weights,2,sigma^2,"/")
        sw <- colSums(w)
        xb <- colSums(w*lag)/sw; yb <- colSums(w*obs)/sw
        if(ar) {
          numerator <- denominator <- 0
          for(j in 1:2) {
            numerator <- numerator+sum(w[,j]*(lag-xb[j])*(obs-yb[j]))
            denominator <- denominator+sum(w[,j]*(lag-xb[j])^2)
          }
          if(denominator<=0) break
          new_phi <- min(phi_bound,max(-phi_bound,numerator/denominator))
        } else new_phi <- 0
        new_c <- yb-new_phi*xb
      }
      residual <- outer(obs-new_phi*lag,c(1,1))-matrix(new_c,n,2,byrow=TRUE)
      if(switching_variance) new_sigma <- sqrt(colSums(weights*residual^2)/occupancy)
      else new_sigma <- rep(sqrt(sum(weights*residual^2)/n),2)
      new_sigma <- pmax(sd_floor,new_sigma)
      next_fit <- ms_filter(obs,new_c,rep(new_phi,2),new_sigma,new_P,y0,prior)
      gain <- next_fit$loglik-current$loglik
      if(gain < -1e-7*(1+abs(current$loglik))) stop("EM likelihood decreased")
      history <- c(history,next_fit$loglik)
      current <- next_fit; intercept <- new_c; phi <- new_phi
      sigma <- new_sigma; P <- new_P
      if(abs(gain)<tol*(1+abs(current$loglik))) {converged<-TRUE;break}
    }
    candidates[[start]] <- list(fit=current,history=history,converged=converged,
                                iterations=length(history)-1L)
  }
  valid <- which(vapply(candidates,function(x)x$converged,logical(1)))
  if(!length(valid)) stop("No EM start converged; increase maxit or revise specification")
  chosen <- valid[which.max(vapply(candidates[valid],function(x)x$fit$loglik,numeric(1)))]
  best <- candidates[[chosen]]
  # Labels: low intercept first, or low variance first for the zero-mean model.
  order <- if(zero_mean) order(best$fit$sigma) else order(best$fit$c)
  f <- best$fit
  f <- ms_filter(obs,f$c[order],f$phi[order],f$sigma[order],f$P[order,order],
                 y0,prior[order])
  f$index <- index; f$converged <- TRUE; f$history <- best$history
  f$iterations <- best$iterations; f$successful_starts <- length(valid)
  f$start_loglik <- vapply(candidates,function(x)x$fit$loglik,numeric(1))
  f$sd_floor <- sd_floor; f$probability_floor <- probability_floor
  f$boundary <- min(f$sigma)<=sd_floor*(1+1e-6) ||
    any(f$P<=probability_floor*(1+1e-6)) ||
    (ar && max(abs(f$phi))>=phi_bound*(1-1e-6))
  f$npar <- (if(zero_mean) 0L else 2L)+as.integer(ar)+
    (if(switching_variance) 2L else 1L)+2L
  f$aic <- -2*f$loglik+2*f$npar
  f$bic <- -2*f$loglik+log(n)*f$npar
  f
}

# Exact conditional first and second moments, integrating over future regimes.
ms_forecast_moments <- function(last_y, state_prob, c, phi, sigma, P, horizon=12L) {
  K <- ms_check_model(c,phi,sigma,P)
  if(length(state_prob)!=K || min(state_prob)<0 || abs(sum(state_prob)-1)>1e-10 ||
     horizon<1 || horizon!=as.integer(horizon)) stop("Invalid forecast inputs")
  a <- state_prob; b <- last_y*a; d <- last_y^2*a
  means <- variances <- numeric(horizon); states <- matrix(0,horizon,K)
  for(h in seq_len(horizon)) {
    next_a <- as.vector(crossprod(P,a)); next_b <- as.vector(crossprod(P,b))
    next_d <- as.vector(crossprod(P,d))
    b <- c*next_a+phi*next_b
    d <- (c^2+sigma^2)*next_a+2*c*phi*next_b+phi^2*next_d
    a <- next_a
    means[h] <- sum(b); variances[h] <- sum(d)-sum(b)^2; states[h,] <- a
  }
  list(mean=means,variance=variances,state_probability=states)
}

# Two-state simulation of the predictive distribution; fitted parameters fixed.
ms_forecast_draws <- function(last_y, state_prob, c, phi, sigma, P,
                              horizon=12L, draws=20000L) {
  if(ms_check_model(c,phi,sigma,P)!=2L) stop("This simulator uses two states")
  if(length(state_prob)!=2L || min(state_prob)<0 || abs(sum(state_prob)-1)>1e-10 ||
     horizon<1 || horizon!=as.integer(horizon) || draws<1 || draws!=as.integer(draws))
    stop("Invalid forecast inputs")
  state <- ifelse(runif(draws)<state_prob[1],1L,2L)
  y <- rep(last_y,draws); result <- matrix(0,draws,horizon)
  for(h in seq_len(horizon)) {
    state <- ifelse(runif(draws)<P[state,1],1L,2L)
    y <- c[state]+phi[state]*y+sigma[state]*rnorm(draws)
    result[,h] <- y
  }
  result
}

ms_shade <- function(x, indicator, col="grey90") {
  if(length(x)!=length(indicator)) stop("Shading dates and indicators must align")
  r <- rle(as.logical(indicator)); ends <- cumsum(r$lengths)
  starts <- c(1L,head(ends,-1L)+1L); y <- par("usr")[3:4]
  numeric_x <- as.numeric(x)
  boundaries <- c(numeric_x[1]-(numeric_x[2]-numeric_x[1])/2,
                  (head(numeric_x,-1)+tail(numeric_x,-1))/2,
                  tail(numeric_x,1)+diff(tail(numeric_x,2))/2)
  for(j in which(r$values)) rect(boundaries[starts[j]],y[1],boundaries[ends[j]+1L],
                                 y[2],col=col,border=NA)
  invisible(NULL)
}
