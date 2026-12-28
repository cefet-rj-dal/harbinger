#' @title Pruned Exact Linear Time (PELT)
#' @description
#' Multiple change-point detection using the PELT algorithm for Gaussian
#' mean/variance with Liu-Wu-Zidek (LWZ) penalty.
#'
#' @details
#' PELT performs optimal partitioning while pruning candidate change-point
#' locations to achieve near-linear computational cost.
#'
#' @return `hcp_pelt` object.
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
#' # Configure the PELT detector
#' model <- hcp_pelt()
#'
#' # Fit the detector (no-op for PELT)
#' model <- fit(model, dataset$serie)
#'
#' # Run detection
#' detection <- detect(model, dataset$serie)
#'
#' # Show detected change points
#' print(detection[(detection$event),])
#'
#' @references
#' - Killick R, Fearnhead P, Eckley IA (2012). Optimal detection of changepoints
#'   with a linear computational cost. JASA, 107(500):1590–1598.
#' - Liu J, Wu S, Zidek JV (1997). On segmented multivariate regression.
#'   Statistica Sinica, 7(2):497-525.
#'
#' @export
hcp_pelt <- function() {
  obj <- harbinger()
  class(obj) <- append("hcp_pelt", class(obj))
  return(obj)
}

#' @exportS3Method detect hcp_pelt
detect.hcp_pelt <- function(obj, serie, ...) {
  # Validate input
  if(is.null(serie)) stop("No data was provided for computation", call. = FALSE)

  # Normalize indexing and omit NAs
  obj <- obj$har_store_refs(obj, serie)

  # Run native PELT on mean/variance (LWZ penalty, min_size = 5)
  bkps <- .har_cpt_pelt(obj$serie, cost = "meanvar", min_size = 5L)

  # Convert breakpoints to boolean vector
  cp <- rep(FALSE, length(obj$serie))
  if (length(bkps) > 0L)
    cp[bkps] <- TRUE

  # Restore to original indexing
  detection <- obj$har_restore_refs(obj, change_points = cp)

  return(detection)
}
