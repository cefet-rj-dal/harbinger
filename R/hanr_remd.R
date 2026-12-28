#'@title Anomaly detector using REMD
#'@description Anomaly detection using REMD with EMD-based decomposition.
#'The detector decomposes the series, selects components according to curvature,
#'and flags large residual deviations as anomalies.
#'Wraps the EMD-based model presented in the `forecast` package.
#'The internal ARIMA adjustment is fitted on `ts_data(..., sw = 1)`, which is
#'the aligned single-series representation expected by raw-series forecasters in
#'`tspredit`.
#'@param noise Noise amplitude for the decomposition.
#'@param trials Number of trials used by the decomposition step.
#'@return `hanr_remd` object
#'
#'@examples
#'library(daltoolbox)
#'
#' # Load anomaly example data
#' data(examples_anomalies)
#'
#' # Use a simple example
#' dataset <- examples_anomalies$point_anomaly
#' head(dataset)
#'
#' # Configure REMD detector
#' model <- hanr_remd()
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
#' - Souza, J., Paixão, E., Fraga, F., Baroni, L., Alves, R. F. S., Belloze, K., Dos Santos, J.,
#'   Bezerra, E., Porto, F., Ogasawara, E. REMD: A Novel Hybrid Anomaly Detection Method Based on
#'   EMD and ARIMA. Proceedings of the International Joint Conference on Neural Networks, 2024.
#'   doi:10.1109/IJCNN60899.2024.10651192
#' - Huang NE, Shen Z, Long SR, Wu MC, Shih HH, Zheng Q, Yen N-C, Tung CC,
#'   Liu HH (1998). The empirical mode decomposition and the Hilbert spectrum
#'   for nonlinear and non-stationary time series analysis. Proc. R. Soc. Lond. A,
#'   454(1971):903-995.
#'
#'@export
hanr_remd <- function(noise = 0.1, trials = 5) {
  obj <- hanr_emd(noise, trials)
  class(obj) <- append("hanr_remd", class(obj))

  hutils <- harutils()
  obj$har_distance <- hutils$har_deviation_l1
  obj$har_outliers <- hutils$har_filter_ratio

  return(obj)
}

#'@importFrom stats median
#'@importFrom stats sd
fc_roughness <- function(x) {
  firstD <- diff(x)
  sd_fd <- sd(firstD)
  if (is.na(sd_fd) || sd_fd == 0) return(0)
  normFirstD <- (firstD - mean(firstD)) / sd_fd
  roughness <- (diff(normFirstD) ** 2) / 4
  return(mean(roughness))
}

#'@importFrom tspredit ts_data
#'@importFrom tspredit ts_arima
#'@importFrom daltoolbox transform
#'@importFrom daltoolbox fit_curvature_min
#'@importFrom stats median
#'@importFrom stats sd
#'@exportS3Method detect hanr_remd
detect.hanr_remd <- function(obj, serie, ...) {
  if (is.null(serie))
    stop("No data was provided for computation", call. = FALSE)

  # Normalize indexing and omit NAs
  obj <- obj$har_store_refs(obj, serie)

  obj$sw_size <- length(obj$serie)

  # Native deterministic EMD decomposition (drop-in for hht::CEEMD)
  ceemd.result <- .har_ceemd(obj$serie)

  obj$model <- ceemd.result
  #  calculate roughness for each imf
  vec <- vector()
  for (n in 1:obj$model$nimf) {
    vec[n] <- fc_roughness(obj$model[["imf"]][, n])
  }

  vec <- cumsum(vec)

  #  Minimum curvature to choose split index of roughness trend
  if (obj$model$nimf < 4) {
    div <- 1L
  } else {
    res <- daltoolbox::transform(daltoolbox::fit_curvature_min(), vec)
    div <- res$x
  }
  sum_high_freq <- obj$model[["imf"]][, 1]

  if (div > 1) {
    for (k in 2:div) {
      sum_high_freq <- sum_high_freq + obj$model[["imf"]][, k]
    }
  }

  # ARIMA in tspredit consumes aligned raw-series data, so use the single-
  # column ts_data contract instead of building a supervised projection.
  ts <- tspredit::ts_data(sum_high_freq, 1)
  model <- tspredit::ts_arima()
  model <- fit(model, x = ts)
  # Keep only the numeric fitted path in case future regressors attach
  # forecasting metadata to the return object.
  adjust <- as.vector(predict(model, x = ts))

  # Calculation of inverse probability
  res <- obj$har_distance(adjust - sum_high_freq)
  anomalies <- obj$har_outliers(res)
  anomalies <- obj$har_outliers_check(anomalies, res, obj$serie)

  # Restore detections to original indexing
  detection <- obj$har_restore_refs(obj, anomalies = anomalies, res = res)

  return(detection)
}
