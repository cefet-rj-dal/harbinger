#' @title Discord discovery using Matrix Profile (Keogh++ STOMP)
#' @description
#' Discovers unusual subsequences (discords) as local maxima of the canonical
#' Keogh Matrix Profile (STOMP) separated by the exclusion zone `round(w / 2)`,
#' enhanced with the Complexity Annotation Vector (Batista & Keogh 2014;
#' Dau & Keogh 2017) and adaptive statistical thresholding via `har_outliers`
#' when `qtd = NULL` (or Keogh Top-K discords when `qtd = k`).
#'
#' @param w Integer. Subsequence window size (must be >= 4).
#' @param qtd Integer or NULL. Number of top discords to return (Keogh Top-K),
#'   or `NULL` (default) for adaptive statistical thresholding.
#' @param annotation Logical. Weight the Matrix Profile by the Complexity
#'   Annotation Vector (Dau & Keogh 2017) when TRUE.
#' @return `hdis_mp` object.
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
#' # Configure discord discovery via Matrix Profile
#' model <- hdis_mp(w = 10)
#'
#' # Fit the model
#' model <- fit(model, dataset$serie)
#'
#' # Run detection
#' detection <- detect(model, dataset$serie)
#'
#' # Show detected discords
#' print(detection[(detection$event),])
#'
#' @references
#' - Keogh E, Lin J, Fu A (2005). HOT SAX: Efficiently Finding the Most Unusual
#'   Time Series Subsequence. IEEE ICDM 2005. doi:10.1109/ICDM.2005.79
#' - Batista GEAPA, Keogh EJ, Tataw OM, de Souza VMA (2014). CID: an efficient
#'   complexity-invariant distance for time series. DMKD 28(3):634-669.
#' - Yeh CCM, Zhu Y, Ulanova L, Begum N, Ding Y, Dau HA, Silva DF, Mueen A,
#'   Keogh E (2016). Matrix Profile I: All Pairs Similarity Joins for Time
#'   Series. IEEE ICDM 2016. doi:10.1109/ICDM.2016.0179
#' - Zhu Y, Zimmerman Z, Senobari NS, Yeh CCM, Funning G, Mueen A, Brisk P,
#'   Keogh E (2016). Matrix Profile II: STOMP. IEEE ICDM 2016.
#'   doi:10.1109/ICDM.2016.0085
#' - Dau HA, Keogh E (2017). Matrix Profile V: A Generic Technique to
#'   Incorporate Domain Knowledge into Motif Discovery. ACM SIGKDD 2017.
#'   doi:10.1145/3097983.3097993
#'
#'@export
hdis_mp <- function(w = 4, qtd = NULL, annotation = TRUE) {
  obj <- harbinger()
  obj$w <- w
  obj$qtd <- qtd
  obj$annotation <- annotation
  class(obj) <- append("hdis_mp", class(obj))
  return(obj)
}

#'@exportS3Method detect hdis_mp
detect.hdis_mp <- function(obj, serie, ...) {
  if (is.null(serie)) stop("No data was provided for computation", call. = FALSE)
  if (!(is.numeric(obj$w) && obj$w >= 4)) stop("Window size must be at least 4", call. = FALSE)
  if (!is.null(obj$qtd) && !(is.numeric(obj$qtd) && obj$qtd >= 1)) {
    stop("qtd must be NULL or an integer >= 1", call. = FALSE)
  }

  n <- length(serie)
  non_na <- which(!is.na(serie))
  clean <- as.numeric(stats::na.omit(serie))
  if (length(clean) < obj$w) stop("Series length after removing NAs must be at least w", call. = FALSE)

  res_mp <- .har_mp_stomp(clean, as.integer(obj$w))
  mp_f <- ifelse(is.finite(res_mp$mp), res_mp$mp, 0)
  av <- .har_mp_complexity_av(clean, as.integer(obj$w))
  cmp <- if (isTRUE(obj$annotation)) mp_f * av else mp_f

  if (!is.null(obj$qtd)) {
    picks <- .har_mp_greedy_peaks(cmp, res_mp$e_zone, k = as.integer(obj$qtd))
  } else {
    pos <- pmax(cmp - stats::median(cmp), 0)
    idx_out <- obj$har_outliers(pos)
    out <- rep(FALSE, length(cmp))
    if (length(idx_out) > 0L) out[idx_out] <- TRUE
    masked <- ifelse(out, cmp, -Inf)
    picks <- .har_mp_greedy_peaks(masked, res_mp$e_zone, k = NULL)
  }

  outliers <- data.frame(event = rep(FALSE, length(clean)), seq = rep(NA_character_, length(clean)))
  for (i in seq_along(picks)) {
    outliers$event[picks[i]] <- TRUE
    outliers$seq[picks[i]] <- as.character(i)
  }

  detection <- data.frame(idx = 1:n, event = FALSE, type = "", seq = NA_character_, seqlen = NA_integer_)
  detection$event[non_na] <- outliers$event
  detection$type[detection$event] <- "discord"
  detection$seq[non_na] <- outliers$seq
  detection$seqlen[detection$event] <- as.integer(obj$w)
  return(detection)
}
