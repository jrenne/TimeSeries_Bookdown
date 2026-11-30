# Run scripts from the book root or the extracted folder containing 'practice'.
multivariate_data <- function(file) {
  path <- file.path("practice", "multivariate", "data", file)
  if (!file.exists(path)) stop("Open the folder containing 'practice' as your R working directory.")
  read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
}

companion_matrix <- function(Phi) {
  k <- nrow(Phi[[1]]); p <- length(Phi)
  F <- matrix(0, k * p, k * p)
  F[1:k, ] <- do.call(cbind, Phi)
  if (p > 1L) F[(k + 1L):(k * p), 1:(k * (p - 1L))] <- diag(k * (p - 1L))
  F
}

fit_var <- function(y, p = 3L, first = p + 1L) {
  y <- as.matrix(y); storage.mode(y) <- "double"
  stopifnot(all(is.finite(y)), p >= 1L, p == as.integer(p),
            first > p, first <= nrow(y))
  k <- ncol(y)
  if (is.null(colnames(y))) colnames(y) <- paste0("y", seq_len(k))
  rows <- first:nrow(y)
  X <- matrix(1, length(rows), 1L, dimnames = list(NULL, "intercept"))
  for (lag in seq_len(p)) {
    block <- y[rows - lag, , drop = FALSE]
    colnames(block) <- paste0(colnames(y), "_L", lag)
    X <- cbind(X, block)
  }
  qrx <- qr(X)
  if (qrx$rank != ncol(X) || nrow(X) <= ncol(X)) stop("VAR design is rank deficient or too large.")
  coefficients <- qr.coef(qrx, y[rows, , drop = FALSE])
  residuals <- y[rows, , drop = FALSE] - X %*% coefficients
  Phi <- lapply(seq_len(p), function(j) t(coefficients[1L + (j - 1L) * k + seq_len(k), , drop = FALSE]))
  Omega <- crossprod(residuals) / nrow(residuals)  # Gaussian ML convention.
  dimnames(Omega) <- list(colnames(y), colnames(y))
  list(y = y, p = p, first = first, rows = rows, k = k, n = length(rows),
       X = X, coefficients = coefficients, intercept = coefficients[1, ],
       residuals = residuals, Phi = Phi, Omega = Omega,
       radius = max(Mod(eigen(companion_matrix(Phi), only.values = TRUE)$values)))
}

granger_test <- function(fit, source, target) {
  drop <- paste0(source, "_L", seq_len(fit$p))
  restricted <- fit$X[, !colnames(fit$X) %in% drop, drop = FALSE]
  response <- fit$y[fit$rows, target]
  rr <- qr.resid(qr(restricted), response)
  rss_r <- sum(rr^2)
  rss_u <- sum(fit$residuals[, target]^2)
  df <- fit$n - ncol(fit$X)
  statistic <- max(0, (rss_r - rss_u) / fit$p) / (rss_u / df)
  data.frame(source = source, target = target, F = statistic,
             restrictions = fit$p, residual_df = df,
             p_value = pf(statistic, fit$p, df, lower.tail = FALSE))
}

var_irfs <- function(Phi, B, horizon = 20L) {
  stopifnot(horizon >= 0L, horizon == as.integer(horizon))
  k <- nrow(B)
  response <- array(0, c(k, ncol(B), horizon + 1L))
  response[, , 1] <- B
  if (horizon > 0L) for (h in 1:horizon) {
    for (j in seq_len(min(h, length(Phi)))) {
      response[, , h + 1L] <- response[, , h + 1L] + Phi[[j]] %*% response[, , h - j + 1L]
    }
  }
  response
}

recursive_impact <- function(fit, ordering) {
  stopifnot(setequal(ordering, colnames(fit$y)), !anyDuplicated(ordering))
  permutation <- match(ordering, colnames(fit$y))
  L <- t(chol(fit$Omega[permutation, permutation]))
  B <- matrix(0, fit$k, fit$k, dimnames = list(colnames(fit$y), ordering))
  B[permutation, ] <- L
  B
}

policy_irf <- function(fit, ordering, horizon = 20L, rate_impact = .25) {
  B <- recursive_impact(fit, ordering)
  shock <- match("rate", ordering)
  if (abs(B["rate", shock]) < 1e-10) stop("Cannot normalize a near-zero rate impact.")
  response <- var_irfs(fit$Phi, B, horizon)[, shock, ]
  response <- response * rate_impact / B["rate", shock]
  rownames(response) <- colnames(fit$y)
  response
}

bq_irfs <- function(fit, horizon = 40L) {
  stopifnot(fit$k == 2L, fit$radius < 1)
  S <- solve(diag(2) - Reduce(`+`, fit$Phi))
  long <- t(chol(S %*% fit$Omega %*% t(S)))[, 2:1]
  B <- solve(S, long)
  if (B[1, 1] < 0) B[, 1] <- -B[, 1]
  if ((S %*% B)[1, 2] < 0) B[, 2] <- -B[, 2]
  response <- var_irfs(fit$Phi, B, horizon)
  growth <- response[1, , ]
  gnp_level <- t(apply(growth, 1, cumsum))
  list(B = B, long = S %*% B, response = response,
       gnp_level = gnp_level, unemployment = response[2, , ])
}

simulate_bootstrap <- function(fit, residual_vectors) {
  y <- fit$y
  # Keep all presample observations fixed, including any held back for common dates.
  for (i in seq_along(fit$rows)) {
    t <- fit$rows[i]
    conditional <- fit$intercept
    for (j in seq_len(fit$p)) conditional <- conditional + as.vector(fit$Phi[[j]] %*% y[t - j, ])
    y[t, ] <- conditional + residual_vectors[i, ]
  }
  y
}

bootstrap_policy <- function(fit, ordering, horizon = 20L, replications = 399L, seed = 3304L) {
  if (fit$radius >= 1) stop("The fitted VAR must be stable for this exercise.")
  stopifnot(replications >= 20L, replications == as.integer(replications))
  set.seed(seed)
  centered <- sweep(fit$residuals, 2L, colMeans(fit$residuals))
  draws <- array(NA_real_, c(fit$k, horizon + 1L, replications))
  radii <- numeric(replications)
  for (b in seq_len(replications)) {
    sampled <- centered[sample.int(fit$n, fit$n, replace = TRUE), , drop = FALSE]
    generated <- simulate_bootstrap(fit, sampled)
    refit <- fit_var(generated, p = fit$p, first = fit$first)
    radii[b] <- refit$radius
    # Recompute covariance, Cholesky identification and 25-bp normalization.
    draws[, , b] <- policy_irf(refit, ordering, horizon)
  }
  list(point = policy_irf(fit, ordering, horizon),
       lower = apply(draws, c(1, 2), quantile, probs = .025, names = FALSE),
       upper = apply(draws, c(1, 2), quantile, probs = .975, names = FALSE),
       draws = draws, radii = radii, unstable_fraction = mean(radii >= 1),
       fit = fit, replications = replications, ordering = ordering)
}

plot_policy_comparison <- function(curves, labels) {
  variables <- rownames(curves[[1]])
  old <- par(mfrow = c(length(variables), 1), mar = c(3, 4, 2, 1))
  on.exit(par(old))
  for (v in variables) {
    values <- do.call(cbind, lapply(curves, function(x) x[v, ]))
    matplot(0:(nrow(values) - 1L), values, type = "l", lty = seq_along(curves),
            col = c("black", "grey45"), lwd = 2,
            xlab = "Quarters after impact", ylab = "Percentage points", main = v)
    abline(h = 0, col = "grey70")
    legend("topright", labels, lty = seq_along(curves), col = c("black", "grey45"),
           lwd = 2, bty = "n", cex = .75)
  }
}

plot_bootstrap_bands <- function(results, labels) {
  variables <- rownames(results[[1]]$point)
  h <- 0:(ncol(results[[1]]$point) - 1L)
  old <- par(mfrow = c(length(variables), 1), mar = c(3, 4, 2, 1))
  on.exit(par(old))
  for (m in seq_along(results)) for (j in seq_along(variables)) {
    out <- results[[m]]
    limits <- range(unlist(lapply(results, function(x) c(x$point[j, ], x$lower[j, ], x$upper[j, ]))), 0)
    plot(h, out$point[j, ], type = "n", ylim = limits,
         xlab = "Quarters after impact", ylab = "Percentage points",
         main = paste(labels[m], "--", variables[j]))
    polygon(c(h, rev(h)), c(out$lower[j, ], rev(out$upper[j, ])),
            col = "grey88", border = NA)
    abline(h = 0, col = "grey60")
    lines(h, out$point[j, ], lwd = 2)
  }
}
