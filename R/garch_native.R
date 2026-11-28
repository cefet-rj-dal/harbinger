# Native ARMA(1,1)-GARCH(1,1) MLE and log-volatility segmentation for harbinger.
#
# Self-contained base-R implementation (stats::optim L-BFGS-B) mirroring
# pyharbinger's garch.py so harbinger no longer depends on `rugarch`.

.har_garch_unpack <- function(params) {
  mu <- params[1L]
  phi <- params[2L]
  theta <- params[3L]
  omega <- exp(params[4L])
  ea <- exp(params[5L])
  eb <- exp(params[6L])
  denom <- 1 + ea + eb
  alpha <- 0.998 * ea / denom
  beta <- 0.998 * eb / denom
  list(mu = mu, phi = phi, theta = theta, omega = omega, alpha = alpha, beta = beta)
}

.har_garch_filter <- function(ys, params) {
  p <- .har_garch_unpack(params)
  n <- length(ys)
  eps <- numeric(n)
  h <- numeric(n)
  eps[1L] <- ys[1L] - p$mu
  h[1L] <- max(p$omega / max(1 - p$alpha - p$beta, 1e-4), 1e-6)
  for (t in 2L:n) {
    eps[t] <- (ys[t] - p$mu) - p$phi * (ys[t - 1L] - p$mu) - p$theta * eps[t - 1L]
    h[t] <- max(p$omega + p$alpha * eps[t - 1L]^2 + p$beta * h[t - 1L], 1e-8)
  }
  list(eps = eps, h = h)
}

# Fit Gaussian ARMA(1,1)-GARCH(1,1) by constrained L-BFGS-B MLE.
.har_garch_fit <- function(y) {
  y <- as.numeric(y)
  n <- length(y)
  y_mean <- mean(y)
  y_std <- sqrt(mean((y - y_mean)^2))
  if (n < 4L || y_std < 1e-12) {
    return(list(
      resid = rep(0, n),
      sigma = rep(1, n),
      std_resid = rep(0, n),
      params = list(mu = y_mean, phi = 0, theta = 0, omega = 1, alpha = 0, beta = 0)
    ))
  }
  ys <- (y - y_mean) / y_std

  neg_ll <- function(params) {
    if (abs(params[2L]) >= 0.995 || abs(params[3L]) >= 0.995) return(1e12)
    f <- .har_garch_filter(ys, params)
    ll <- 0.5 * sum(log(f$h) + (f$eps^2) / f$h)
    if (is.finite(ll)) ll else 1e12
  }

  x0 <- c(0, 0.5, 0, log(0.05), 0, log(8))
  lower <- c(-5, -0.99, -0.99, -12, -8, -8)
  upper <- c(5, 0.99, 0.99, 4, 8, 8)
  opt <- stats::optim(x0, neg_ll, method = "L-BFGS-B", lower = lower, upper = upper)
  p <- .har_garch_unpack(opt$par)
  f <- .har_garch_filter(ys, opt$par)
  sigma <- sqrt(f$h)
  list(
    resid = f$eps * y_std,
    sigma = sigma * y_std,
    std_resid = f$eps / sigma,
    params = list(
      mu = y_mean + p$mu * y_std,
      phi = p$phi,
      theta = p$theta,
      omega = p$omega * (y_std^2),
      alpha = p$alpha,
      beta = p$beta
    )
  )
}

# BIC-penalized binary segmentation for step changes in log conditional variance.
.har_garch_binseg_logh <- function(log_h, min_seg = 25L, pen_scale = 8.0) {
  n <- length(log_h)
  v_glob <- mean((log_h - mean(log_h))^2)
  if (n < 2L * min_seg || v_glob < 1e-12) return(integer(0))
  y <- (log_h - mean(log_h)) / sqrt(v_glob)
  pen <- pen_scale * log(n)
  breaks <- integer(0)

  sse <- function(seg) {
    c0 <- seg - mean(seg)
    sum(c0 * c0)
  }

  recurse <- function(lo, hi) {
    if ((hi - lo + 1L) < 2L * min_seg) return(invisible(NULL))
    base <- sse(y[lo:hi])
    best_gain <- 0
    best_cp <- -1L
    # k is 1-based start of right segment (matches Python 0-based split index k)
    for (k in (lo + min_seg):(hi - min_seg + 1L)) {
      gain <- base - (sse(y[lo:(k - 1L)]) + sse(y[k:hi]))
      if (gain > best_gain) {
        best_gain <- gain
        best_cp <- k
      }
    }
    if (best_gain > pen) {
      breaks <<- c(breaks, best_cp)
      recurse(lo, best_cp - 1L)
      recurse(best_cp, hi)
    }
  }

  recurse(1L, n)
  sort(breaks)
}

.har_garch_merge_close <- function(breaks, min_gap = 15L) {
  if (length(breaks) == 0L) return(integer(0))
  breaks <- sort(unique(breaks))
  merged <- breaks[1L]
  for (cp in breaks[-1L]) {
    if ((cp - merged[length(merged)]) >= min_gap) {
      merged <- c(merged, cp)
    }
  }
  merged
}
