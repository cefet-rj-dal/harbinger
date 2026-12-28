#' @title Motif discovery using Matrix Profile (Keogh++ STOMP)
#' @description
#' Discovers repeated subsequences (motifs) using the canonical Keogh Matrix
#' Profile (STOMP) with optional Flatness Annotation Vector (Dau & Keogh 2017,
#' Matrix Profile V) to suppress trivial low-variance segments.
#'
#' @param w Integer. Subsequence window size (must be >= 4).
#' @param qtd Integer. Minimum number of occurrences to classify a motif group (>= 2).
#' @param n_motifs Integer. Maximum number of motif groups to extract (default 1).
#' @param n_neighbors Integer. Maximum extra occurrences gathered per motif group (default 10).
#' @param radius Numeric. Radius multiplier around the motif pair distance (default 3).
#' @param annotation Logical. Apply Flatness Annotation Vector (Dau & Keogh 2017) when TRUE.
#' @return `hmo_mp` object.
#'
#' @examples
#' library(daltoolbox)
#'
#' # Load motif example data
#' data(examples_motifs)
#'
#' # Use a simple sequence example
#' dataset <- examples_motifs$synthetic_motif
#' head(dataset)
#'
#' # Configure motif discovery via Matrix Profile
#' model <- hmo_mp(w = 4, qtd = 3)
#'
#' # Fit the model
#' model <- fit(model, dataset$serie)
#'
#' # Run detection
#' detection <- detect(model, dataset$serie)
#'
#' # Show detected motifs
#' print(detection[(detection$event),])
#'
#' @references
#' - Yeh CCM, Zhu Y, Ulanova L, Begum N, Ding Y, Dau HA, Silva DF, Mueen A,
#'   Keogh E (2016). Matrix Profile I: All Pairs Similarity Joins for Time
#'   Series. IEEE ICDM 2016. doi:10.1109/ICDM.2016.0179
#' - Zhu Y, Zimmerman Z, Senobari NS, Yeh CCM, Funning G, Mueen A, Brisk P,
#'   Keogh E (2016). Matrix Profile II: STOMP. IEEE ICDM 2016.
#'   doi:10.1109/ICDM.2016.0085
#' - Dau HA, Keogh E (2017). Matrix Profile V: A Generic Technique to
#'   Incorporate Domain Knowledge into Motif Discovery. ACM SIGKDD 2017.
#'   doi:10.1145/3097983.3097993
#' - Batista GEAPA, Keogh EJ, Tataw OM, de Souza VMA (2014). CID: an efficient
#'   complexity-invariant distance for time series. Data Mining and Knowledge
#'   Discovery, 28(3):634-669.
#'
#'@export
hmo_mp <- function(w = 4, qtd = 2, n_motifs = 1, n_neighbors = 10, radius = 3, annotation = TRUE) {
  obj <- harbinger()
  obj$w <- w
  obj$qtd <- qtd
  obj$n_motifs <- n_motifs
  obj$n_neighbors <- n_neighbors
  obj$radius <- radius
  obj$annotation <- annotation
  class(obj) <- append("hmo_mp", class(obj))
  return(obj)
}

#'@exportS3Method detect hmo_mp
detect.hmo_mp <- function(obj, serie, ...) {
  if (is.null(serie)) stop("No data was provided for computation", call. = FALSE)
  if (!(is.numeric(obj$w) && obj$w >= 4)) stop("Window size must be at least 4", call. = FALSE)
  if (!(is.numeric(obj$qtd) && obj$qtd >= 2)) stop("qtd must be at least 2", call. = FALSE)

  n <- length(serie)
  non_na <- which(!is.na(serie))
  clean <- as.numeric(stats::na.omit(serie))
  if (length(clean) < obj$w) stop("Series length after removing NAs must be at least w", call. = FALSE)

  res_mp <- .har_mp_stomp(clean, as.integer(obj$w))
  mp <- res_mp$mp
  mpi <- res_mp$mpi
  e_zone <- res_mp$e_zone
  av <- .har_mp_flatness_av(clean, as.integer(obj$w))

  mp_size <- length(mp)
  finite_mp <- mp[is.finite(mp)]
  max_mp <- if (length(finite_mp) > 0L) max(finite_mp) else 0
  cmp <- if (isTRUE(obj$annotation)) mp + (1 - av) * max_mp else mp

  groups <- list()
  max_attempts <- max(as.integer(obj$n_motifs) * 4L, as.integer(obj$n_motifs))
  for (attempt in seq_len(max_attempts)) {
    if (length(groups) >= obj$n_motifs) break
    valid <- is.finite(cmp) & !is.na(mpi) & is.finite(cmp[pmax(1L, pmin(mp_size, ifelse(is.na(mpi), 1L, mpi)))])
    if (!any(valid)) break

    cand <- ifelse(valid, cmp, Inf)
    min_idx <- which.min(cand)
    pair_idx <- mpi[min_idx]
    motif_dist <- mp[min_idx]
    pair <- sort(c(min_idx, pair_idx))

    dp <- .har_mp_mass(clean, min_idx, as.integer(obj$w), res_mp$stats)
    dist_limit <- max(motif_dist * obj$radius, 1e-6)
    dp[dp > dist_limit] <- Inf
    for (anchor in pair) {
      dp[max(1L, anchor - e_zone):min(mp_size, anchor + e_zone)] <- Inf
    }

    neighbors <- .har_mp_greedy_neighbors(dp, e_zone, as.integer(obj$n_neighbors))
    group <- c(pair, neighbors)

    for (pos in group) {
      cmp[max(1L, pos - e_zone):min(mp_size, pos + e_zone)] <- Inf
    }

    if (length(group) >= obj$qtd) {
      groups[[length(groups) + 1L]] <- group
    }
  }

  outliers <- data.frame(event = rep(FALSE, length(clean)), seq = rep(NA_character_, length(clean)))
  for (i in seq_along(groups)) {
    mot <- groups[[i]]
    outliers$event[mot] <- TRUE
    outliers$seq[mot] <- as.character(i)
  }

  detection <- data.frame(idx = 1:n, event = FALSE, type = "", seq = NA_character_, seqlen = NA_integer_)
  detection$event[non_na] <- outliers$event
  detection$type[detection$event] <- "motif"
  detection$seq[non_na] <- outliers$seq
  detection$seqlen[detection$event] <- as.integer(obj$w)
  return(detection)
}
