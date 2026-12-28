#' @title Anomaly detector using Wavelets
#' @description
#' Multiresolution decomposition via wavelets; anomalies are flagged where
#' aggregated wavelet detail coefficients indicate unusual energy.
#'
#' @details
#' The series is decomposed with a native Maximal Overlap Discrete Wavelet
#' Transform (MODWT, Percival & Walden, 2000) aligned with `tspredit` /
#' `pytspredit.wavelet`, and detail bands are aggregated to compute a magnitude
#' signal thresholded using `harutils()`.
#'
#' @param filter Character. Available wavelet filters: `haar`, `d4`, `la8`, `bl14`, `c6`.
#' @return `hanr_wavelet` object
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
#' # Configure wavelet-based anomaly detector
#' model <- hanr_wavelet()
#'
#' # Fit the model
#' model <- fit(model, dataset$serie)
#'
#' # Run detection
#' detection <- detect(model, dataset$serie)
#'
#' # Show detected anomalies
#' print(detection[(detection$event),])
#'
#' @references
#' - Mallat S (1989). A theory for multiresolution signal decomposition: The wavelet
#'   representation. IEEE Transactions on Pattern Analysis and Machine Intelligence, 11(7):674-693.
#' - Percival DB, Walden AT (2000). Wavelet Methods for Time Series Analysis.
#'   Cambridge University Press.
#' - Ogasawara, E., Salles, R., Porto, F., Pacitti, E. Event Detection in Time Series. 1st ed.
#'   Cham: Springer Nature Switzerland, 2025. doi:10.1007/978-3-031-75941-3
#'
#' @export
hanr_wavelet <- function(filter = "haar") {
  obj <- harbinger()
  obj$filter <- filter

  class(obj) <- append("hanr_wavelet", class(obj))
  return(obj)
}

# Native MODWT pyramid (Percival & Walden, 2000), aligned with tspredit / pytspredit.wavelet.
.har_wave_coef <- list(
  haar = list(
    g = c(0.707106781186547, 0.707106781186547),
    h = c(0.707106781186547, -0.707106781186547)
  ),
  d4 = list(
    g = c(0.482962913144534, 0.836516303737808, 0.224143868042013, -0.12940952255126),
    h = c(-0.12940952255126, -0.224143868042013, 0.836516303737808, -0.482962913144534)
  ),
  la8 = list(
    g = c(-0.0757657147893407, -0.0296355276459541, 0.497618667632458, 0.803738751805216,
          0.297857795605542, -0.0992195435769354, -0.0126039672622612, 0.0322231006040713),
    h = c(0.0322231006040713, 0.0126039672622612, -0.0992195435769354, -0.297857795605542,
          0.803738751805216, -0.497618667632458, -0.0296355276459541, 0.0757657147893407)
  ),
  bl14 = list(
    g = c(0.0120154192834842, 0.0172133762994439, -0.0649080035533744, -0.064131289818917,
          0.360218460898555, 0.781921593296555, 0.483610915693782, -0.0568044768822707,
          -0.101010920866413, 0.0447423494687405, 0.0204642075778225, -0.0181266051311065,
          -0.0032832978473081, 0.0022918339541009),
    h = c(0.0022918339541009, 0.0032832978473081, -0.0181266051311065, -0.0204642075778225,
          0.0447423494687405, 0.101010920866413, -0.0568044768822707, -0.483610915693782,
          0.781921593296555, -0.360218460898555, -0.064131289818917, 0.0649080035533744,
          0.0172133762994439, -0.0120154192834842)
  ),
  c6 = list(
    g = c(-0.0156557285289848, -0.0727326213410511, 0.384864856538113,
          0.85257204164239, 0.337897670951159, -0.0727322757411889),
    h = c(-0.0727322757411889, -0.337897670951159, 0.85257204164239,
          -0.384864856538113, -0.0727326213410511, 0.0156557285289848)
  )
)

.har_wave_roll <- function(v, k) {
  n <- length(v)
  v[((seq_len(n) - 1L - k) %% n) + 1L]
}

.har_modwt <- function(x, filter = "haar", J = NULL) {
  co <- .har_wave_coef[[filter]]
  if (is.null(co)) stop(sprintf("Unsupported wavelet filter: %s", filter), call. = FALSE)
  gt <- co$g / sqrt(2)
  ht <- co$h / sqrt(2)
  L <- length(co$g)
  v <- as.numeric(x)
  n <- length(v)
  levels <- if (is.null(J)) max(1L, as.integer(floor(log2(n)))) else as.integer(J)
  W <- matrix(0.0, nrow = n, ncol = levels)
  for (j in seq_len(levels)) {
    s <- 2L^(j - 1L)
    wj <- numeric(n)
    vj <- numeric(n)
    for (l in seq_len(L)) {
      shifted <- .har_wave_roll(v, s * (l - 1L))
      wj <- wj + ht[l] * shifted
      vj <- vj + gt[l] * shifted
    }
    W[, j] <- wj
    v <- vj
  }
  list(W = W, V = v)
}

#'@importFrom stats residuals
#'@importFrom stats na.omit
#'@exportS3Method detect hanr_wavelet
detect.hanr_wavelet <- function(obj, serie, ...) {
  # Validate input
  if(is.null(serie)) stop("No data was provided for computation", call. = FALSE)

  # Normalize indexing and omit NAs
  obj <- obj$har_store_refs(obj, serie)

  wt <- .har_modwt(obj$serie, filter = obj$filter)

  # Aggregate detail bands as anomaly magnitude
  w_component <- rowSums(wt$W)

  # Distance and outlier detection
  res <- obj$har_distance(w_component)
  anomalies <- obj$har_outliers(res)

  anomalies <- obj$har_outliers_check(anomalies, res, obj$serie)

  # Restore detections to original indexing
  detection <- obj$har_restore_refs(obj, anomalies = anomalies, res = res)
  return(detection)
}
