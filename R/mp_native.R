# Native Matrix Profile (STOMP / MASS) and Annotation Vectors for harbinger.
#
# Self-contained base-R implementation of the Keogh Matrix Profile framework
# (STOMP, Zhu et al. / Keogh 2016; MASS via stats::fft) and Dau & Keogh (2017)
# Flatness / Complexity Annotation Vectors, mirroring pyharbinger's
# matrix_profile.py so harbinger no longer depends on `tsmp`.

# Sliding dot product QT between query q (length w) and every window of x.
.har_mp_sliding_dot <- function(x, q) {
  n <- length(x)
  w <- length(q)
  p <- stats::nextn(n + w)
  fx <- stats::fft(c(x, rep(0, p - n)))
  fq <- stats::fft(c(rev(q), rep(0, p - w)))
  conv <- Re(stats::fft(fx * fq, inverse = TRUE)) / p
  conv[w:n]
}

# Sliding population mean and standard deviation (ddof = 0, matching STOMP/stumpy).
.har_mp_stats <- function(x, w) {
  n <- length(x)
  m <- n - w + 1L
  c1 <- c(0, cumsum(x))
  c2 <- c(0, cumsum(x * x))
  mu <- (c1[(w + 1L):(n + 1L)] - c1[1L:m]) / w
  var <- pmax((c2[(w + 1L):(n + 1L)] - c2[1L:m]) / w - mu * mu, 0)
  list(mu = mu, sigma = sqrt(var))
}

# Z-normalized Euclidean distance profile (MASS) from subsequence at 1-based idx.
.har_mp_mass <- function(x, idx, w, st = NULL) {
  if (is.null(st)) st <- .har_mp_stats(x, w)
  m <- length(x) - w + 1L
  if (st$sigma[idx] < 1e-12) return(rep(Inf, m))
  qt <- .har_mp_sliding_dot(x, x[idx:(idx + w - 1L)])
  d2 <- 2 * w * (1 - (qt - w * st$mu[idx] * st$mu) / (w * st$sigma[idx] * st$sigma))
  d <- sqrt(pmax(d2, 0))
  d[st$sigma < 1e-12] <- Inf
  d
}

# Exact 1-D z-normalized Matrix Profile via STOMP with Keogh exclusion zone round(w / 2).
.har_mp_stomp <- function(x, w) {
  x <- as.numeric(x)
  n <- length(x)
  m <- n - w + 1L
  e_zone <- as.integer(floor(w * 0.5 + 0.5 + 1e-12))

  st <- .har_mp_stats(x, w)
  mu <- st$mu
  sigma <- st$sigma

  qt1 <- .har_mp_sliding_dot(x, x[1L:w])
  qt <- qt1

  mp <- rep(Inf, m)
  mpi <- rep(NA_integer_, m)

  for (i in seq_len(m)) {
    if (i > 1L) {
      qt <- c(
        qt1[i],
        qt[-m] - x[i - 1L] * x[1L:(m - 1L)] + x[i + w - 1L] * x[(w + 1L):n]
      )
    }
    if (sigma[i] < 1e-12) next
    d2 <- 2 * w * (1 - (qt - w * mu[i] * mu) / (w * sigma[i] * sigma))
    d <- sqrt(pmax(d2, 0))
    d[sigma < 1e-12] <- Inf
    lo <- max(1L, i - e_zone)
    hi <- min(m, i + e_zone)
    d[lo:hi] <- Inf

    best <- which.min(d)
    if (length(best) > 0L && is.finite(d[best])) {
      mp[i] <- d[best]
      mpi[i] <- best
    }
  }

  list(mp = mp, mpi = mpi, e_zone = e_zone, stats = st)
}

# Flatness Annotation Vector in {0, 1} (Dau & Keogh 2017, Matrix Profile V §3.1).
.har_mp_flatness_av <- function(x, w, rel_tol = 1e-3) {
  st <- .har_mp_stats(x, w)
  g_std <- sqrt(mean((x - mean(x))^2))
  thresh <- max(rel_tol * g_std, 1e-12)
  as.numeric(st$sigma >= thresh)
}

# Complexity Annotation Vector in [0, 1] (Batista & Keogh 2014; Dau & Keogh 2017 §3.2).
.har_mp_complexity_av <- function(x, w) {
  n <- length(x)
  m <- n - w + 1L
  st <- .har_mp_stats(x, w)
  diffs_sq <- diff(x)^2
  cs <- c(0, cumsum(diffs_sq))
  ce <- sqrt(pmax(cs[w:n] - cs[1L:m], 0))
  ce[st$sigma < 1e-12] <- 0
  lo <- min(ce)
  hi <- max(ce)
  if ((hi - lo) <= 1e-12) return(rep(1, m))
  (ce - lo) / (hi - lo)
}

# Greedy non-overlapping neighbor selection sorted by distance.
.har_mp_greedy_neighbors <- function(dp, e_zone, n_neighbors) {
  ord <- order(dp)
  dists <- dp[ord]
  neighbors <- integer(0)
  for (j in seq_len(n_neighbors)) {
    if (length(dists) == 0L || !is.finite(dists[1L])) break
    picked <- ord[1L]
    neighbors <- c(neighbors, picked)
    ord <- ord[-1L]
    dists <- dists[-1L]
    keep <- abs(ord - picked) >= e_zone
    ord <- ord[keep]
    dists <- dists[keep]
  }
  neighbors
}

# Greedy non-overlapping peak selection separated by e_zone.
.har_mp_greedy_peaks <- function(score, e_zone, k = NULL) {
  work <- score
  mp_size <- length(work)
  limit <- if (is.null(k)) mp_size else as.integer(k)
  picks <- integer(0)
  for (j in seq_len(limit)) {
    if (!any(is.finite(work))) break
    idx <- which.max(work)
    if (!is.finite(work[idx])) break
    picks <- c(picks, idx)
    lo <- max(1L, idx - e_zone)
    hi <- min(mp_size, idx + e_zone)
    work[lo:hi] <- -Inf
  }
  picks
}
