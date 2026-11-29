# Native base-R offline change-point segmentation (AMOC, BinSeg, PELT).
# Mirrors Python pyharbinger/_cpt_native.py for exact R <-> Python parity.

.har_cpt_eps_var <- 1e-10
.har_cpt_tie_tol <- 1e-12

.har_cpt_prefix_sums <- function(x) {
  xc <- as.numeric(x)
  xc <- xc - mean(xc)
  list(
    c1 = c(0.0, cumsum(xc)),
    c2 = c(0.0, cumsum(xc * xc))
  )
}

# s, e are 0-based exclusive bounds matching Python (segment x[(s+1):e], len m = e - s)
.har_cpt_cost_meanvar <- function(ps, s, e) {
  m <- e - s
  ss <- (ps$c2[e + 1L] - ps$c2[s + 1L]) - (ps$c1[e + 1L] - ps$c1[s + 1L])^2 / m
  v <- max(ss / m, .har_cpt_eps_var)
  m * (log(v) + 1.0)
}

.har_cpt_cost_mean <- function(ps, s, e) {
  m <- e - s
  ss <- (ps$c2[e + 1L] - ps$c2[s + 1L]) - (ps$c1[e + 1L] - ps$c1[s + 1L])^2 / m
  max(ss, 0.0)
}

.har_cpt_lwz_penalty <- function(n, n_params = 3.0) {
  log_n <- log(max(n, 2L))
  2.0 * 0.299 * n_params * (log_n^2.1)
}

.har_cpt_amoc <- function(x, cost = "meanvar", min_size = 2L, penalty = NULL) {
  arr <- as.numeric(x)
  n <- length(arr)
  min_size <- as.integer(min_size)
  if (n < 2L * min_size) return(integer(0))
  ps <- .har_cpt_prefix_sums(arr)
  cfn <- if (cost == "meanvar") .har_cpt_cost_meanvar else .har_cpt_cost_mean
  base_cost <- cfn(ps, 0L, n)
  best_tau <- -1L
  best_cost <- Inf
  for (tau in seq.int(min_size, n - min_size)) {
    val <- cfn(ps, 0L, tau) + cfn(ps, tau, n)
    if (val < best_cost - .har_cpt_tie_tol) {
      best_cost <- val
      best_tau <- tau
    }
  }
  if (best_tau < 0L) return(integer(0))
  if (!is.null(penalty) && (base_cost - best_cost) <= penalty) return(integer(0))
  as.integer(best_tau)
}

.har_cpt_binseg <- function(x, Q = 2L, cost = "meanvar", min_size = 2L, penalty = NULL) {
  arr <- as.numeric(x)
  n <- length(arr)
  Q <- as.integer(Q)
  min_size <- as.integer(min_size)
  if (n < 2L * min_size || Q <= 0L) return(integer(0))
  ps <- .har_cpt_prefix_sums(arr)
  cfn <- if (cost == "meanvar") .har_cpt_cost_meanvar else .har_cpt_cost_mean
  segments <- list(c(0L, n))
  cpts <- integer(0)
  for (iter in seq_len(Q)) {
    best_gain <- -Inf
    best_tau <- -1L
    best_seg_idx <- -1L
    for (seg_idx in seq_along(segments)) {
      s <- segments[[seg_idx]][1L]
      e <- segments[[seg_idx]][2L]
      if (e - s < 2L * min_size) next
      base_cost <- cfn(ps, s, e)
      for (tau in seq.int(s + min_size, e - min_size)) {
        gain <- base_cost - (cfn(ps, s, tau) + cfn(ps, tau, e))
        if (gain > best_gain + .har_cpt_tie_tol) {
          best_gain <- gain
          best_tau <- tau
          best_seg_idx <- seg_idx
        }
      }
    }
    if (best_tau < 0L) break
    if (!is.null(penalty) && best_gain <= penalty) break
    seg <- segments[[best_seg_idx]]
    segments <- segments[-best_seg_idx]
    segments[[length(segments) + 1L]] <- c(seg[1L], best_tau)
    segments[[length(segments) + 1L]] <- c(best_tau, seg[2L])
    cpts <- c(cpts, best_tau)
  }
  sort(as.integer(cpts))
}

.har_cpt_pelt <- function(x, cost = "meanvar", min_size = 5L, penalty = NULL) {
  arr <- as.numeric(x)
  n <- length(arr)
  min_size <- as.integer(min_size)
  if (n < 2L * min_size) return(integer(0))
  ps <- .har_cpt_prefix_sums(arr)
  cfn <- if (cost == "meanvar") .har_cpt_cost_meanvar else .har_cpt_cost_mean
  pen <- if (is.null(penalty)) .har_cpt_lwz_penalty(n) else as.numeric(penalty)

  F_val <- rep(Inf, n + 1L)
  prev_idx <- rep(-1L, n + 1L)
  F_val[1L] <- -pen
  candidates <- 0L

  for (t in seq.int(min_size, n)) {
    best_val <- Inf
    best_s <- -1L
    n_cand <- length(candidates)
    fc_vals <- rep(NA_real_, n_cand)
    for (i in seq_len(n_cand)) {
      s <- candidates[i]
      if (t - s >= min_size) {
        fc <- F_val[s + 1L] + cfn(ps, s, t)
        val <- fc + pen
        fc_vals[i] <- fc
        if (val < best_val - .har_cpt_tie_tol) {
          best_val <- val
          best_s <- s
        }
      }
    }
    F_val[t + 1L] <- best_val
    prev_idx[t + 1L] <- best_s

    keep <- is.na(fc_vals) | (fc_vals <= best_val + .har_cpt_tie_tol)
    new_candidates <- candidates[keep]
    next_start <- t - min_size + 1L
    if (next_start >= min_size) {
      new_candidates <- c(new_candidates, next_start)
    }
    candidates <- new_candidates
  }

  cpts <- integer(0)
  cur <- prev_idx[n + 1L]
  while (cur > 0L) {
    cpts <- c(cpts, cur)
    cur <- prev_idx[cur + 1L]
  }
  sort(as.integer(cpts))
}
