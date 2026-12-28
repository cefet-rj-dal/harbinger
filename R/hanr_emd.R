#' @title Anomaly detector using EMD
#' @description
#' Empirical Mode Decomposition to extract intrinsic mode functions and flag
#' anomalies from high-frequency components. Uses the native deterministic EMD
#' shared across the DAL stack (no `hht` dependency).
#'
#' @param noise Numeric. Noise amplitude for CEEMD.
#' @param trials Integer. Number of CEEMD trials.
#' @return `hanr_emd` object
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
#' # Configure EMD-based anomaly detector
#' model <- hanr_emd()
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
#' - Huang NE, Shen Z, Long SR, Wu MC, Shih HH, Zheng Q, Yen N-C, Tung CC,
#'   Liu HH (1998). The empirical mode decomposition and the Hilbert spectrum
#'   for nonlinear and non-stationary time series analysis. Proc. R. Soc. Lond. A,
#'   454(1971):903-995.
#'
#'@export
hanr_emd <- function(noise = 0.1, trials = 5) {
  obj <- harbinger()
  obj$noise <- noise
  obj$trials <- trials

  hutils <- harutils()
  obj$har_outliers_check <- hutils$har_candidate_selection_highgroup

  class(obj) <- append("hanr_emd", class(obj))
  return(obj)
}

#'@importFrom stats median
#'@importFrom stats sd
#'@exportS3Method detect hanr_emd
detect.hanr_emd <- function(obj, serie, ...) {
  # Validate input
  if(is.null(serie)) stop("No data was provided for computation", call. = FALSE)

  # Normalize indexing and omit NAs
  obj <- obj$har_store_refs(obj, serie)

  # Native deterministic EMD decomposition (drop-in for hht::CEEMD)
  ceemd.result <- .har_ceemd(obj$serie)

  obj$model <- ceemd.result

  # Use the highest-frequency IMF as anomaly signal
  sum_high_freq <- obj$model[["imf"]][,1]

  # Distance and outlier detection on high-frequency component
  res <- obj$har_distance(sum_high_freq)
  anomalies <- obj$har_outliers(res)
  anomalies <- obj$har_outliers_check(anomalies, res, obj$serie)

  # Restore detections to original indexing
  detection <- obj$har_restore_refs(obj, anomalies = anomalies, res = res)

  return(detection)
}



