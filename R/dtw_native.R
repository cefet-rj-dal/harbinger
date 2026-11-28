# Native Dynamic Time Warping (DTW) and DTW Barycenter Averaging (DBA) for harbinger.
#
# Self-contained base-R implementation (Sakoe & Chiba 1978; Petitjean et al. 2011)
# mirroring pyharbinger's clustering.py so harbinger no longer depends on `dtwclust`.

.har_dtw_cost_matrix <- function(a, b, window = NULL) {
  L <- length(a)
  band <- if (is.null(window)) L else max(as.integer(window), 0L)
  dp <- matrix(Inf, nrow = L + 1L, ncol = L + 1L)
  dp[1L, 1L] <- 0
  for (i in seq_len(L)) {
    j_lo <- max(1L, i - band)
    j_hi <- min(L, i + band)
    ai <- a[i]
    for (j in j_lo:j_hi) {
      diff <- ai - b[j]
      dp[i + 1L, j + 1L] <- diff * diff + min(dp[i, j + 1L], dp[i + 1L, j], dp[i, j])
    }
  }
  dp
}

.har_dtw_distance <- function(a, b, window = NULL) {
  if (length(a) == 1L) return(abs(a[1L] - b[1L]))
  dp <- .har_dtw_cost_matrix(a, b, window = window)
  sqrt(dp[nrow(dp), ncol(dp)])
}

.har_dtw_path <- function(a, b, window = NULL) {
  L <- length(a)
  if (L == 1L) return(matrix(c(1L, 1L), nrow = 1L))
  dp <- .har_dtw_cost_matrix(a, b, window = window)
  i <- L
  j <- L
  ti <- integer(0)
  si <- integer(0)
  while (i > 0L && j > 0L) {
    ti <- c(ti, i)
    si <- c(si, j)
    diag <- dp[i, j]
    up <- dp[i, j + 1L]
    left <- dp[i + 1L, j]
    if (diag <= up && diag <= left) {
      i <- i - 1L
      j <- j - 1L
    } else if (up <= left) {
      i <- i - 1L
    } else {
      j <- j - 1L
    }
  }
  cbind(rev(ti), rev(si))
}

.har_dtw_dba_fit <- function(data, centers, window = NULL, max_iter = 20L) {
  n_win <- nrow(data)
  seq_len_w <- ncol(data)
  k <- max(1L, min(as.integer(centers), n_win))

  ord <- order(rowMeans(data))
  if (k == 1L) {
    init_pos <- (n_win %/% 2L) + 1L
  } else {
    init_pos <- as.integer(floor(((0:(k - 1L)) * (n_win - 1L)) / (k - 1L) + 0.5)) + 1L
  }
  centroids <- data[ord[init_pos], , drop = FALSE]

  labels <- rep(-1L, n_win)
  for (it in seq_len(max_iter)) {
    if (seq_len_w == 1L) {
      dists <- abs(outer(data[, 1L], centroids[, 1L], "-"))
    } else {
      dists <- matrix(0, nrow = n_win, ncol = k)
      for (i in seq_len(n_win)) {
        xi <- data[i, ]
        for (c in seq_len(k)) {
          dists[i, c] <- .har_dtw_distance(xi, centroids[c, ], window = window)
        }
      }
    }
    new_labels <- max.col(-dists, ties.method = "first")
    if (identical(new_labels, labels)) break
    labels <- new_labels

    for (c in seq_len(k)) {
      idx <- which(labels == c)
      if (length(idx) == 0L) next
      members <- data[idx, , drop = FALSE]
      if (seq_len_w == 1L) {
        centroids[c, 1L] <- mean(members[, 1L])
      } else {
        acc <- numeric(seq_len_w)
        cnt <- numeric(seq_len_w)
        ref <- centroids[c, ]
        for (r in seq_len(nrow(members))) {
          x <- members[r, ]
          p <- .har_dtw_path(ref, x, window = window)
          for (m in seq_len(nrow(p))) {
            acc[p[m, 1L]] <- acc[p[m, 1L]] + x[p[m, 2L]]
            cnt[p[m, 1L]] <- cnt[p[m, 1L]] + 1
          }
        }
        centroids[c, ] <- ifelse(cnt > 0, acc / pmax(cnt, 1), ref)
      }
    }
  }
  centroids
}
