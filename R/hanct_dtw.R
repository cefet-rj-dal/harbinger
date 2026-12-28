#' @title Anomaly/discord detector using native DTW + DBA clustering
#' @description
#' Distance-based anomaly and discord detection using Dynamic Time Warping (DTW)
#' with DTW Barycenter Averaging (DBA) centroids (Sakoe & Chiba 1978; Berndt &
#' Clifford 1994; Petitjean et al. 2011). When `seq == 1`, isolated observations
#' are labeled as anomalies; when `seq > 1`, subsequences are labeled as discords.
#' Self-contained base-R implementation shared across the DAL stack.
#'
#' @param seq Integer. Subsequence (sliding-window) size (default 1).
#' @param centers Integer or NA. Number of centroids (`NA` defaults to `ceil(log10(n))`).
#' @param window Integer or NULL. Optional Sakoe-Chiba warping band width.
#' @param max_iter Integer. Maximum DTW-DBA clustering iterations (default 20).
#' @return `hanct_dtw` object.
#'
#' @examples
#' library(daltoolbox)
#'
#' # Load anomaly example data
#' data(examples_anomalies)
#'
#' # Use a simple example
#' dataset <- examples_anomalies$point_anomaly
#' head(dataset)
#'
#' # Configure DTW-based detector
#' model <- hanct_dtw()
#'
#' # Fit the model
#' model <- fit(model, dataset$serie)
#'
#' # Run detection
#' detection <- detect(model, dataset$serie)
#'
#' # Show detected events
#' print(detection[(detection$event),])
#'
#' @references
#' - Sakoe H, Chiba S (1978). Dynamic programming algorithm optimization for
#'   spoken word recognition. IEEE Trans. ASSP, 26(1):43-49.
#'   doi:10.1109/TASSP.1978.1163055
#' - Berndt DJ, Clifford J (1994). Using Dynamic Time Warping to Find Patterns
#'   in Time Series. KDD-94 Workshop, pp. 359-370.
#' - Petitjean F, Ketterlin A, Gancarski P (2011). A global averaging method for
#'   dynamic time warping, with applications to clustering. Pattern Recognition,
#'   44(3):678-693. doi:10.1016/j.patcog.2010.09.013
#' - Ogasawara E, Salles R, Porto F, Pacitti E (2025). Event Detection in Time
#'   Series. 1st ed. Cham: Springer Nature Switzerland. doi:10.1007/978-3-031-75941-3
#'
#' @export
hanct_dtw <- function(seq = 1, centers = NA, window = NULL, max_iter = 20) {
  obj <- harbinger()
  obj$seq <- as.integer(seq)
  obj$centers <- centers
  obj$window <- window
  obj$max_iter <- as.integer(max_iter)
  class(obj) <- append("hanct_dtw", class(obj))
  return(obj)
}

#'@importFrom stats na.omit
#'@exportS3Method fit hanct_dtw
fit.hanct_dtw <- function(obj, serie, ...) {
  clean <- as.numeric(stats::na.omit(serie))
  if (is.na(obj$centers)) {
    obj$centers <- max(1L, as.integer(ceiling(log(length(clean), 10))))
  }
  data <- unclass(as.matrix(tspredit::ts_data(clean, obj$seq)))
  obj$centroids <- .har_dtw_dba_fit(
    data,
    centers = as.integer(obj$centers),
    window = obj$window,
    max_iter = as.integer(obj$max_iter)
  )
  return(obj)
}

#'@importFrom stats na.omit
#'@exportS3Method detect hanct_dtw
detect.hanct_dtw <- function(obj, serie, ...) {
  if (is.null(serie)) stop("No data was provided for computation", call. = FALSE)
  obj <- obj$har_store_refs(obj, serie)
  if (is.null(obj$centroids)) obj <- fit(obj, obj$serie)

  sx <- unclass(as.matrix(tspredit::ts_data(obj$serie, obj$seq)))
  values <- sx[, ncol(sx)]

  if (obj$seq == 1L) {
    dists <- abs(outer(sx[, 1L], obj$centroids[, 1L], "-"))
    res <- apply(dists, 1L, min)
  } else {
    n_win <- nrow(sx)
    k <- nrow(obj$centroids)
    res <- numeric(n_win)
    for (i in seq_len(n_win)) {
      xi <- sx[i, ]
      best <- Inf
      for (c in seq_len(k)) {
        d <- .har_dtw_distance(xi, obj$centroids[c, ], window = obj$window)
        if (d < best) best <- d
      }
      res[i] <- best
    }
  }

  res <- obj$har_distance(res)
  anomalies <- obj$har_outliers(res)
  anomalies <- obj$har_outliers_check(anomalies, res, values)
  threshold <- attr(anomalies, "threshold")

  res <- c(rep(0, obj$seq - 1L), res)
  anomalies <- c(rep(FALSE, obj$seq - 1L), anomalies)
  attr(anomalies, "threshold") <- threshold
  detection <- obj$har_restore_refs(obj, anomalies = anomalies, res = res)

  if (obj$seq != 1L) {
    i <- detection$type == "anomaly"
    detection$type[i] <- "discord"
    detection$seq[i] <- obj$seq
    detection$seqlen[i] <- obj$seq
  }

  return(detection)
}
