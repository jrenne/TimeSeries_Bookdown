# Run from the course root or the extracted folder containing 'practice'.
cointeg_data <- function(file) {
  path <- file.path("practice", "cointegration", "data", file)
  if (!file.exists(path)) stop("Open the folder containing 'practice' as your R working directory.")
  read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
}

horizon_correlations <- function(d, horizons = c(1L, 4L, 20L)) {
  n <- nrow(d)
  do.call(rbind, lapply(horizons, function(h) data.frame(horizon = h,
    observations = n - h,
    correlation = cor(d$x[(h+1):n] - d$x[1:(n-h)], d$y[(h+1):n] - d$y[1:(n-h)]))))
}

plot_comovement <- function(d) {
  old <- par(mfrow=c(1,2),mar=c(4,4,2,1)); on.exit(par(old))
  show <- seq_len(min(160L,nrow(d)))
  matplot(d$time[show],d[show,c("x","y")],type="l",lty=1:2,col=c("black","grey45"),
          xlab="Quarter index",ylab="Arbitrary units",main="First 160 observations")
  legend("topleft",c("x","y"),lty=1:2,col=c("black","grey45"),bty="n")
  tab <- horizon_correlations(d,1:40)
  plot(tab$horizon,tab$correlation,type="l",lwd=2,ylim=c(-1,1),
       xlab="Differencing horizon (quarters)",ylab="Correlation",main="Full sample of 2,000")
  abline(h=0,col="grey60",lty=3)
}

conditional_paths <- function(M, initial = c(2,0), horizon = 12L) {
  paths <- matrix(NA_real_,horizon+1L,2); paths[1,] <- initial
  for (h in seq_len(horizon)) paths[h+1L,] <- M %*% paths[h,]
  data.frame(horizon=0:horizon,y1=paths[,1],y2=paths[,2],z=paths[,1]-paths[,2])
}

pair_regressions <- function(d) {
  fits <- lapply(split(d,d$pair),function(z) lm(y~x,data=z))
  table <- do.call(rbind,lapply(names(fits),function(name) {
    f <- fits[[name]]; e <- residuals(f)
    data.frame(pair=name,slope=unname(coef(f)[2]),R_squared=summary(f)$r.squared,
      residual_sd=sd(e),residual_acf1=as.numeric(acf(e,lag.max=1,plot=FALSE)$acf[2]))
  }))
  list(fits=fits,table=table)
}

plot_pairs <- function(d, result) {
  old <- par(mfrow=c(2,2),mar=c(4,4,2,1)); on.exit(par(old))
  for(name in names(result$fits)) {
    z <- d[d$pair==name,]; f <- result$fits[[name]]
    matplot(z$time,cbind(z$y,fitted(f)),type="l",lty=1:2,col=c("black","grey45"),
      xlab="Time index",ylab="Level",main=paste("Pair",name,": y and fitted y"))
    plot(z$time,residuals(f),type="l",xlab="Time index",ylab="Residual",
         main=paste("Pair",name,": level residuals")); abline(h=0,col="grey65")
  }
}

# Optional recomputation; reading the saved table requires only base R.
po_results <- function(d, name) {
  if (!requireNamespace("tseries",quietly=TRUE)) stop("Recomputing tests needs 'tseries'; use the saved CSV instead.")
  do.call(rbind,lapply(c(TRUE,FALSE),function(short) {
    warnings <- character()
    fit <- withCallingHandlers(tseries::po.test(cbind(d$y,d$x),demean=TRUE,lshort=short),
      warning=function(w) {warnings <<- c(warnings,conditionMessage(w));invokeRestart("muffleWarning")})
    lower <- any(grepl("smaller than printed",warnings))
    upper <- any(grepl("greater than printed",warnings))
    display <- if(lower) "< 0.01" else if(upper) "> 0.15" else sprintf("%.4f",fit$p.value)
    # Demeaned Z-alpha, two variables: PO Table Ia, matching tseries source.
    critical <- -20.49
    data.frame(dataset=name,dependent="y",regressor="x",deterministic="Intercept; no trend",
      test="Phillips-Ouliaris Z-alpha",null="No cointegration",bandwidth_rule=if(short) "short" else "long",
      truncation_lag=unname(fit$parameter),statistic=unname(fit$statistic),critical_5pct=critical,
      rejection_tail="Left",p_value_display=display,
      p_value_note=if(lower) "Below lower tabulation bound" else if(upper) "Above upper tabulation bound" else "Interpolated from table",
      decision_5pct=if(unname(fit$statistic)<critical) "Reject H0" else "Do not reject H0",
      warning=paste(warnings,collapse="; "))
  }))
}

fit_us_ecm <- function(d, reverse_z = FALSE) {
  n <- nrow(d); rate <- d$rate; inflation <- d$inflation
  level <- lm(rate~inflation); z <- residuals(level)
  if(reverse_z) z <- -z
  dr <- diff(rate); dp <- diff(inflation); rows <- 4:n
  frame <- data.frame(date=d$date[rows],rate_change=dr[rows-1L],inflation_change=dp[rows-1L],
    z_lag=z[rows-1L],inflation_lag1=dp[rows-2L],rate_lag1=dr[rows-2L],
    inflation_lag2=dp[rows-3L],rate_lag2=dr[rows-3L])
  terms <- c("z_lag","inflation_lag1","rate_lag1","inflation_lag2","rate_lag2")
  fits <- lapply(c("rate_change","inflation_change"),function(response)
    lm(reformulate(terms,response=response),data=frame))
  names(fits) <- c("rate","inflation")
  contributions <- do.call(rbind,lapply(names(fits),function(name) {
    f <- fits[[name]]; b <- coef(f)
    short <- drop(as.matrix(frame[,terms[-1]]) %*% b[terms[-1]])
    data.frame(date=frame$date,equation=name,z_lag=frame$z_lag,
      intercept=unname(b[1]),error_correction=unname(b["z_lag"])*frame$z_lag,
      short_run=short,fitted=as.numeric(fitted(f)),actual=model.response(model.frame(f)),
      residual=as.numeric(residuals(f)))
  }))
  list(level=level,z=z,frame=frame,fits=fits,contributions=contributions)
}

plot_contributions <- function(contributions, date="2008-10-01") {
  z <- contributions[contributions$date==date,]
  stopifnot(nrow(z)==2)
  old <- par(mfrow=c(1,2),mar=c(5,4,3,1)); on.exit(par(old))
  for(i in 1:2) {
    v <- as.numeric(z[i,c("intercept","error_correction","short_run")])
    barplot(v,names.arg=c("Intercept","Correction","Lagged changes"),col="grey75",border=NA,
      cex.names=.8,ylab="Contribution (percentage points)",
      main=paste(z$equation[i],"change\n",date)); abline(h=0,col="grey45")
  }
}
