#' @title Change-point detector using GARCH (GARCH++)
#' @description
#' Change-point detection for variance and regime shifts using a native
#' ARMA(1,1)-GARCH(1,1) model. Combines BIC-penalized step-change segmentation
#' on log conditional variance (Inclan & Tiao 1994; Kokoszka & Leipus 2000)
#' with ChangeFinder smoothing on standardized GARCH residuals.
#'
#' @param sw_size Sliding window size for ChangeFinder residual smoothing (default 5).
#' @param min_seg Minimum segment length for log-volatility segmentation (default 25).
#' @param pen_scale BIC penalty multiplier for log-volatility breaks (default 8.0).
#' @param min_gap Minimum separation when merging volatility and residual breaks (default 15).
#' @return `hcp_garch` object.
#'
#' @examples
#' library(daltoolbox)
#'
#' # Load change-point example data
#' data(examples_changepoints)
#'
#' # Use an increasing amplitude example
#' dataset <- examples_changepoints$increasing_amplitude
#' head(dataset)
#'
#' # Configure GARCH++ change-point detector
#' model <- hcp_garch()
#'
#' # Fit the model
#' model <- fit(model, dataset$serie)
#'
#' # Run detection
#' detection <- detect(model, dataset$serie)
#'
#' # Show detected change points
#' print(detection[(detection$event),])
#'
#' @references
#' - Engle RF (1982). Autoregressive Conditional Heteroscedasticity. Econometrica, 50(4):987-1007.
#' - Bollerslev T (1986). Generalized Autoregressive Conditional Heteroskedasticity.
#'   Journal of Econometrics, 31(3):307-327.
#' - Inclan C, Tiao GC (1994). Use of Cumulative Sums of Squares for Retrospective
#'   Detection of Changes of Variance. JASA, 89(427):913-923.
#' - Kokoszka P, Leipus R (2000). Change-point estimation in ARCH models. Bernoulli, 6(3):513-539.
#' - Ogasawara E, Salles R, Porto F, Pacitti E (2025). Event Detection in Time Series.
#'   1st ed. Cham: Springer Nature Switzerland. doi:10.1007/978-3-031-75941-3
#'
#' @export
hcp_garch <- function(sw_size = 5, min_seg = 25, pen_scale = 8.0, min_gap = 15) {
  obj <- harbinger()
  obj$sw_size <- sw_size
  obj$min_seg <- min_seg
  obj$pen_scale <- pen_scale
  obj$min_gap <- min_gap
  class(obj) <- append("hcp_garch", class(obj))
  return(obj)
}

#'@importFrom stats lm
#'@importFrom stats residuals
#'@exportS3Method detect hcp_garch
detect.hcp_garch <- function(obj, serie, ...) {
  if (is.null(serie)) stop("No data was provided for computation", call. = FALSE)
  obj <- obj$har_store_refs(obj, serie)
  n <- length(obj$serie)

  fit_g <- .har_garch_fit(obj$serie)
  y <- fit_g$std_resid

  # 1. Step-change segmentation on log conditional variance
  log_h <- log(fit_g$sigma^2 + 1e-12)
  vol_breaks <- .har_garch_binseg_logh(log_h, min_seg = as.integer(obj$min_seg), pen_scale = obj$pen_scale)

  # 2. ChangeFinder-GARCH on standardized residuals
  M2 <- stats::lm(x ~ t, data = data.frame(t = seq_len(n), x = y))
  dist <- obj$har_distance(stats::residuals(M2))
  if (n >= obj$sw_size) {
    u <- mas(dist, obj$sw_size)
    cp_cf <- obj$har_outliers(u)
    cp_cf <- obj$har_outliers_check(cp_cf, u, u)
    threshold <- attr(cp_cf, "threshold")
    cf_breaks <- which(cp_cf) + (obj$sw_size - 1L)
    res_full <- c(rep(0, obj$sw_size - 1L), u)
  } else {
    cf_breaks <- integer(0)
    res_full <- dist
    threshold <- NULL
  }

  merged <- .har_garch_merge_close(c(vol_breaks, cf_breaks), min_gap = as.integer(obj$min_gap))
  cp <- rep(FALSE, n)
  if (length(merged) > 0L) cp[merged] <- TRUE
  attr(cp, "threshold") <- threshold

  detection <- obj$har_restore_refs(obj, change_points = cp, res = res_full)
  return(detection)
}
