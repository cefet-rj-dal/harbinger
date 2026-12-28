#' @title Anomaly detector using GARCH (native ARMA(1,1)-GARCH(1,1))
#' @description
#' Fits a native ARMA(1,1)-GARCH(1,1) Gaussian maximum-likelihood model to
#' capture conditional heteroskedasticity and flags observations with large
#' standardized residuals as anomalies. Self-contained base-R implementation
#' shared across the DAL stack.
#'
#' @return `hanr_garch` object.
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
#' # Configure GARCH anomaly detector
#' model <- hanr_garch()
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
#' - Engle RF (1982). Autoregressive Conditional Heteroscedasticity with Estimates of
#'   the Variance of United Kingdom Inflation. Econometrica, 50(4):987-1007.
#'   doi:10.2307/1912773
#' - Bollerslev T (1986). Generalized Autoregressive Conditional Heteroskedasticity.
#'   Journal of Econometrics, 31(3):307-327. doi:10.1016/0304-4076(86)90063-1
#'
#' @export
hanr_garch <- function() {
  obj <- harbinger()
  class(obj) <- append("hanr_garch", class(obj))
  return(obj)
}

#'@exportS3Method detect hanr_garch
detect.hanr_garch <- function(obj, serie, ...) {
  if (is.null(serie)) stop("No data was provided for computation", call. = FALSE)
  obj <- obj$har_store_refs(obj, serie)

  fit_g <- .har_garch_fit(obj$serie)
  res <- obj$har_distance(fit_g$std_resid)
  anomalies <- obj$har_outliers(res)
  anomalies <- obj$har_outliers_check(anomalies, res, obj$serie)

  detection <- obj$har_restore_refs(obj, anomalies = anomalies, res = res)
  return(detection)
}
