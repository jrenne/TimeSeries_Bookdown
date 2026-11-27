# Course-level constrained Gaussian quasi-likelihood example.
# IdSS::compute.garch returns NEGATIVE log likelihood and uses
# kappa = zeta * (1 - sum(delta)). Keep that public parameter convention.
fit_course_volatility <- function(x, m, r) {
  stopifnot(is.numeric(x), !anyNA(x), m >= 1, r >= 0)
  k <- m + r
  decode <- function(a) {
    z <- c(0, a[-1]); z <- exp(z-max(z))
    c(exp(a[1]), z[-1]/sum(z))
  }
  contributions <- function(a) {
    theta <- decode(a)
    h <- IdSS::compute.garch(theta,x,m,r)$h
    keep <- which(is.finite(h))
    if (length(keep) != length(x)-max(m,r)) stop("Invalid variance path")
    .5*(log(2*pi*h[keep])+x[keep]^2/h[keep])
  }
  objective <- function(a) {
    out <- try(sum(contributions(a)),silent=TRUE)
    if (inherits(out,"try-error") || !is.finite(out)) 1e100 else out
  }
  initial <- if(r == 0) rep(.15,m) else c(rep(.08/m,m),rep(.85/r,r))
  a0 <- c(log(var(x)),log(initial/(1-sum(initial))))
  fit <- nlminb(a0,objective,control=list(iter.max=2000,eval.max=4000,
                                          rel.tol=1e-10))
  if(fit$convergence != 0L) stop("Volatility optimizer did not converge")
  a <- fit$par
  H <- optimHess(a,objective)
  if(min(eigen(H,symmetric=TRUE,only.values=TRUE)$values)<=0)
    stop("Non-positive observed information")
  score <- vapply(seq_along(a),function(j){
    step <- 1e-5*max(1,abs(a[j])); plus <- minus <- a
    plus[j] <- plus[j]+step; minus[j] <- minus[j]-step
    (contributions(plus)-contributions(minus))/(2*step)
  },numeric(length(contributions(a))))
  # Sandwich QMLE covariance under correct conditional variance and regularity.
  Hi <- solve(H)
  Va <- Hi %*% crossprod(score) %*% Hi
  theta <- decode(a)
  J <- matrix(0,k+1,k+1); J[1,1] <- theta[1]
  weights <- theta[-1]
  J[-1,-1] <- diag(weights,k)-tcrossprod(weights)
  V <- J %*% Va %*% t(J)
  result <- IdSS::compute.garch(theta,x,m,r)
  names(theta) <- result$names.param
  list(par=theta, vcov=V, se=sqrt(diag(V)), h=result$h,
       convergence=fit$convergence, objective=fit$objective,
       persistence=sum(theta[-1]), gradient=colSums(score), transformed=a)
}
