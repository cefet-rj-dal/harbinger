#' @title Binary Segmentation (BinSeg)
#' @description
#' Multi-change-point detection via Binary Segmentation on Gaussian
#' mean/variance profile log-likelihood.
#'
#' @details
#' Binary Segmentation recursively partitions the series around the largest
#' detected change until a maximum number of change points or stopping criterion
#' is met. This is a fast heuristic widely used in practice.
#'
#' @param Q Integer. Maximum number of change points to search for.
#' @return `hcp_binseg` object.
#'
#' @examples
#' library(daltoolbox)
#'
#' # Load change-point example data
#' data(examples_changepoints)
#'
#' # Use a simple example
#' dataset <- examples_changepoints$mean_shift
#' head(dataset)
#'
#' # Configure the BinSeg detector
#' model <- hcp_binseg()
#'
#' # Fit the detector (no-op for BinSeg)
#' model <- fit(model, dataset$serie)
#'
#' # Run detection
#' detection <- detect(model, dataset$serie)
#'
#' # Show detected change points
#' print(detection[(detection$event),])
#'
#' @references
#' - Scott AJ, Knott M (1974). A cluster analysis method for grouping means in the analysis of variance. Biometrics, 30(3):507-512.
#' - Vostrikova L (1981). Detecting "disorder" in multidimensional random processes. Soviet Mathematics Doklady, 24, 55–59.
#' - Killick R, Fearnhead P, Eckley IA (2012). Optimal detection of changepoints with a linear computational cost. JASA, 107(500):1590–1598. (context)
#'
#' @export
hcp_binseg <- function(Q = 2) {
  obj <- harbinger()
  obj$Q <- Q
  class(obj) <- append("hcp_binseg", class(obj))
  return(obj)
}

#' @exportS3Method detect hcp_binseg
detect.hcp_binseg <- function(obj, serie, ...) {
  # Validate input
  if(is.null(serie)) stop("No data was provided for computation", call. = FALSE)

  # Normalize indexing and omit NAs
  obj <- obj$har_store_refs(obj, serie)

  # Perform change point detection using native Binary Segmentation
  bkps <- .har_cpt_binseg(obj$serie, Q = obj$Q, cost = "meanvar", min_size = 2L)

  # Convert breakpoints to boolean vector
  cp <- rep(FALSE, length(obj$serie))
  if (length(bkps) > 0L)
    cp[bkps] <- TRUE

  # Restore to original indexing
  detection <- obj$har_restore_refs(obj, change_points = cp)

  return(detection)
}
