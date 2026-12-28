#'@title Anomaly detector using FBIAD
#'@description
#'Forward and Backward Inertial Anomaly Detector (FBIAD) detects anomalies in
#'time series by comparing each observation against both forward and backward
#'inertial context.
#'
#'@param sw_size Window size for FBIAD.
#'@return `hanr_fbiad` object.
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
#' # Configure FBIAD detector
#' model <- hanr_fbiad()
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
#' - Lima, J., Salles, R., Porto, F., Coutinho, R., Alpis, P., Escobar, L., Pacitti, E.,
#'   Ogasawara, E. Forward and Backward Inertial Anomaly Detector: A Novel Time Series
#'   Event Detection Method. Proceedings of the International Joint Conference on Neural
#'   Networks, 2022. doi:10.1109/IJCNN55064.2022.9892088
#' - Ogasawara, E., Salles, R., Porto, F., Pacitti, E. Event Detection in Time Series. 1st ed.
#'   Cham: Springer Nature Switzerland, 2025. doi:10.1007/978-3-031-75941-3
#'
#'@export
hanr_fbiad <- function(sw_size = 30) {
  obj <- harbinger()
  obj$sw_size <- sw_size

  class(obj) <- append("hanr_fbiad", class(obj))
  return(obj)
}

#'@importFrom tspredit ts_data
#'@importFrom stats na.omit
#'@exportS3Method detect hanr_fbiad
detect.hanr_fbiad <- function(obj, serie, ...) {
  # Validate input
  if(is.null(serie)) stop("No data was provided for computation", call. = FALSE)

  # Normalize indexing and omit NAs
  obj <- obj$har_store_refs(obj, serie)

  # Forward window analysis
  sx <- tspredit::ts_data(obj$serie, obj$sw_size)
  ma <- apply(sx, 1, mean)
  valuesF <- sx[, ncol(sx)]
  resF <- obj$har_distance(sx[,ncol(sx)] - ma)
  iF <- obj$har_outliers(resF)
  iF <- obj$har_outliers_check(iF, resF, valuesF)
  iF <- c(rep(FALSE, obj$sw_size-1), iF)
  resF <- c(rep(0, obj$sw_size-1), resF)

  # Backward window analysis (reverse series)
  sx <- tspredit::ts_data(rev(obj$serie), obj$sw_size)
  ma <- apply(sx, 1, mean)
  valuesB <- sx[, ncol(sx)]
  resB <- obj$har_distance(sx[,ncol(sx)] - ma)
  iB <- obj$har_outliers(resB)
  iB <- obj$har_outliers_check(iB, resB, valuesB)
  iB <- rev(iB)
  iB <- c(iB, rep(FALSE, obj$sw_size-1))
  resB <- rev(resB)
  resB <- c(resB, rep(0, obj$sw_size-1))

  # Combine forward and backward evidences
  res <- (resB + resF)/2

  anomalies <- iF | iB

  # Restore detections to original indexing
  detection <- obj$har_restore_refs(obj, anomalies = anomalies, res = res)

  return(detection)
}
