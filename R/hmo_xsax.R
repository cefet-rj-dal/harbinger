#' @title Adaptive XSAX motif discovery
#' @description
#' Discovers repeated subsequences by selecting symbolic resolution from exact
#' word collisions and recurrence support from an occupancy model. Preprocessing
#' is fitted only on an initial temporal prefix. Supplying both `a` and `qtd`
#' reproduces the legacy fixed XSAX operating point.
#'
#' @details
#' The adaptive procedure evaluates `alphabet_candidates` from the finest to the
#' coarsest resolution and retains the first alphabet whose collision rate is at
#' least `collision_floor`. It then estimates an effective vocabulary with the
#' singleton/doubleton estimator and chooses the smallest recurrence support for
#' which the expected number of false motifs does not exceed
#' `false_motif_budget`. Labels are never used during fitting or selection.
#'
#' `trans_xsax()` remains the symbolic encoding component. `hmo_xsax()` adds
#' temporal fitting, adaptive resolution, probabilistic support calibration,
#' overlap exclusion, and non-maximum suppression.
#'
#' @param a Optional integer. Fixed alphabet size. `NULL` (default) enables
#'   collision-based alphabet selection.
#' @param w Integer. Symbolic word/window size.
#' @param qtd Optional integer. Fixed minimum support. `NULL` (default) enables
#'   occupancy-budget calibration.
#' @param t Numeric. Fraction of the initial series used to fit normalization
#'   and empirical quantile breakpoints.
#' @param alphabet_candidates Integer vector evaluated from largest to smallest.
#' @param collision_floor Numeric in `[0,1)`. Minimum exact-word collision rate.
#' @param false_motif_budget Non-negative numeric. Maximum expected number of
#'   false recurrent words under the occupancy model.
#' @param exclusion_radius,nms_radius Non-negative integer temporal radii used
#'   for group exclusion and final non-maximum suppression. Defaults to `w`.
#' @return An `hmo_xsax` object. `detect()` returns the common Harbinger table
#'   and attaches selection details as the `xsax_diagnostics` attribute.
#'
#' @examples
#' library(daltoolbox)
#' data(examples_motifs)
#' serie <- examples_motifs$synthetic_motif$serie
#'
#' # Canonical adaptive XSAX
#' model <- fit(hmo_xsax(w = 3), serie)
#' detection <- detect(model, serie)
#' attr(detection, "xsax_diagnostics")$selected_alphabet
#'
#' # Backward-compatible fixed operating point
#' fixed <- fit(hmo_xsax(a = 37, w = 3, qtd = 3), serie)
#' detect(fixed, serie)
#'
#' @references
#' - Lin J, Keogh E, Lonardi S, Chiu B (2007). A symbolic representation of time series,
#'   with implications for streaming algorithms. Data Mining and Knowledge Discovery 15,
#'   107-144. doi:10.1007/s10618-007-0064-z
#' - Chao A (1984). Nonparametric estimation of the number of classes in a population.
#'   Scandinavian Journal of Statistics 11(4), 265-270.
#' - Ogasawara E, Salles R, Porto F, Pacitti E (2025). Event Detection in Time Series.
#'   Springer Nature Switzerland. doi:10.1007/978-3-031-75941-3
#'
#' @export
hmo_xsax <- function(a = NULL, w = 12L, qtd = NULL, t = 0.3,
                     alphabet_candidates = 40:5, collision_floor = 0.10,
                     false_motif_budget = 10,
                     exclusion_radius = w, nms_radius = w) {
  if (!is.numeric(w) || length(w) != 1L || w < 2L) {
    stop("w must be an integer of at least two", call. = FALSE)
  }
  if (!is.numeric(t) || length(t) != 1L || t <= 0 || t > 1) {
    stop("t must be in (0, 1]", call. = FALSE)
  }
  if (!is.null(a)) a <- .har_xsax_validate_alphabet(a)
  if (!is.null(qtd) && (!is.numeric(qtd) || length(qtd) != 1L || qtd < 2L)) {
    stop("qtd must be NULL or an integer of at least two", call. = FALSE)
  }
  candidates <- if (is.null(a)) alphabet_candidates else a
  candidates <- sort(unique(as.integer(candidates)), decreasing = TRUE)
  invisible(lapply(candidates, .har_xsax_validate_alphabet))
  radii <- c(exclusion_radius, nms_radius)
  if (any(!is.finite(radii)) || any(radii < 0)) {
    stop("exclusion and NMS radii must be non-negative", call. = FALSE)
  }
  obj <- harbinger()
  obj$a <- a
  obj$w <- as.integer(w)
  obj$qtd <- if (is.null(qtd)) NULL else as.integer(qtd)
  obj$t <- as.numeric(t)
  obj$alphabet_candidates <- candidates
  obj$collision_floor <- as.numeric(collision_floor)
  obj$false_motif_budget <- as.numeric(false_motif_budget)
  obj$exclusion_radius <- as.integer(exclusion_radius)
  obj$nms_radius <- as.integer(nms_radius)
  class(obj) <- append("hmo_xsax", class(obj))
  obj
}

#' @exportS3Method fit hmo_xsax
fit.hmo_xsax <- function(obj, serie, ...) {
  if (is.null(serie)) stop("No data was provided for XSAX fitting", call. = FALSE)
  obj <- obj$har_store_refs(obj, serie)
  if (length(obj$serie) < obj$w) stop("series length must be at least w", call. = FALSE)
  n_train <- max(obj$w, floor(length(obj$serie) * obj$t))
  n_train <- min(length(obj$serie), n_train)
  training <- data.frame(value = obj$serie[seq_len(n_train)])
  obj$normalizer <- daltoolbox::fit(daltoolbox::zscore(), training)
  obj$symbol_reference <- as.matrix(daltoolbox::transform(obj$normalizer, training))
  obj$n_train_samples <- n_train
  obj
}

.har_xsax_detect_legacy <- function(obj, serie) {
  obj <- obj$har_store_refs(obj, serie)
  symbols <- daltoolbox::transform(
    daltoolbox::fit(trans_xsax(obj$a), obj$serie), obj$serie
  )
  windows <- tspredit::ts_data(symbols, obj$w)
  words <- apply(windows, 1L, paste0, collapse = "")
  entropy <- vapply(strsplit(words, "", fixed = TRUE), function(chars) {
    probabilities <- table(chars) / length(chars)
    -sum(probabilities * log2(probabilities))
  }, numeric(1L))
  candidates <- data.frame(i = seq_along(words), seq = words, entropy = entropy,
                           stringsAsFactors = FALSE)
  total_count <- NULL
  ranking <- candidates |>
    dplyr::group_by(seq) |>
    dplyr::summarise(total_count = dplyr::n(), entropy = mean(entropy),
                     .groups = "drop") |>
    dplyr::filter(total_count >= obj$qtd) |>
    dplyr::arrange(dplyr::desc(total_count), dplyr::desc(entropy))
  candidates <- candidates[candidates$seq %in% ranking$seq, , drop = FALSE]
  motifs <- NULL
  falsemotifs <- round(obj$w / 2)
  if (nrow(ranking)) for (index in seq_len(nrow(ranking))) {
    motif <- candidates[candidates$seq == ranking$seq[[index]], , drop = FALSE]
    refs <- motif$i
    groups <- split(refs, cumsum(c(1L, diff(refs) != 1L)))
    representatives <- vapply(groups, min, numeric(1L))
    motif <- motif[motif$i %in% representatives, , drop = FALSE]
    if (length(representatives) >= obj$qtd) {
      motifs <- rbind(motifs, motif)
      excluded <- unlist(lapply(-falsemotifs:falsemotifs,
                                function(offset) refs + offset), use.names = FALSE)
      candidates <- candidates[!candidates$i %in% excluded, , drop = FALSE]
    }
  }
  events <- rep(FALSE, length(obj$serie))
  sequences <- rep(NA_character_, length(obj$serie))
  if (!is.null(motifs) && nrow(motifs)) {
    events[motifs$i] <- TRUE
    sequences[motifs$i] <- motifs$seq
  }
  detection <- obj$har_restore_refs(obj, anomalies = events)
  detection$type[detection$type == "anomaly"] <- "motif"
  detection$seq <- NA_character_
  detection$seqlen <- NA_integer_
  detection$seq[obj$non_na] <- sequences
  detection$seqlen[obj$non_na] <- obj$w
  attr(detection, "xsax_diagnostics") <- list(
    method = "XSAX", alphabet_mode = "fixed", support_mode = "fixed",
    selected_alphabet = obj$a, selected_qtd = obj$qtd,
    n_windows = length(words), n_unique_words = length(unique(words)),
    occurrences_after_nms = sum(detection$event)
  )
  detection
}

#' @exportS3Method detect hmo_xsax
detect.hmo_xsax <- function(obj, serie, ...) {
  if (missing(serie) || is.null(serie)) stop("No data was provided for XSAX detection", call. = FALSE)
  if (!is.null(obj$a) && !is.null(obj$qtd)) {
    return(.har_xsax_detect_legacy(obj, serie))
  }
  if (is.null(obj$normalizer) || is.null(obj$symbol_reference)) obj <- fit.hmo_xsax(obj, serie)
  obj <- obj$har_store_refs(obj, serie)
  normalized <- as.matrix(daltoolbox::transform(obj$normalizer, data.frame(value = obj$serie)))
  trials <- vector("list", length(obj$alphabet_candidates))
  prepared_breaks <- .har_xsax_prepare_breaks(
    obj$symbol_reference, obj$alphabet_candidates
  )
  selected <- NULL
  for (index in seq_along(obj$alphabet_candidates)) {
    alphabet_size <- obj$alphabet_candidates[[index]]
    point_symbols <- .har_xsax_discretize(
      normalized, alphabet_size, obj$symbol_reference, prepared_breaks[[index]]
    )
    symbol_windows <- tspredit::ts_data(point_symbols, obj$w)
    words <- .har_xsax_words(symbol_windows)
    unique_words <- length(unique(words))
    selected <- list(
      alphabet_size = alphabet_size, symbols = symbol_windows, words = words,
      n_windows = length(words), n_unique_words = unique_words,
      collision_rate = 1 - unique_words / length(words)
    )
    trials[[index]] <- data.frame(
      alphabet_size = alphabet_size, n_windows = length(words),
      n_unique_words = unique_words, collision_rate = selected$collision_rate
    )
    if (selected$collision_rate >= obj$collision_floor) break
  }
  alphabet_trials <- do.call(rbind, trials[seq_len(index)])
  symbol_windows <- selected$symbols
  words <- selected$words
  occupancy <- NULL
  support <- obj$qtd
  if (is.null(support)) {
    occupancy <- .har_xsax_calibrate_support(
      words, minimum_support = 2L, false_motif_budget = obj$false_motif_budget
    )
    support <- occupancy$selected_qtd
  }
  ranked <- .har_xsax_rank_motifs(
    words, symbol_windows, support, obj$exclusion_radius, obj$nms_radius
  )
  events <- rep(FALSE, length(obj$serie))
  sequences <- rep(NA_character_, length(obj$serie))
  entropies <- rep(NA_real_, length(obj$serie))
  if (!is.null(ranked$motifs) && nrow(ranked$motifs)) events[ranked$motifs$i] <- TRUE
  sequences[seq_along(words)] <- words
  entropies[seq_along(ranked$entropy)] <- ranked$entropy
  detection <- obj$har_restore_refs(obj, anomalies = events)
  detection$type[detection$type == "anomaly"] <- "motif"
  detection$seq <- NA_character_
  detection$seqlen <- NA_integer_
  detection$entropy <- NA_real_
  detection$seq[obj$non_na] <- sequences
  detection$seqlen[detection$event] <- obj$w
  detection$entropy[obj$non_na] <- entropies
  attr(detection, "xsax_diagnostics") <- list(
    method = "XSAX",
    alphabet_mode = if (is.null(obj$a)) "adaptive_collision" else "fixed",
    support_mode = if (is.null(obj$qtd)) "occupancy_budget" else "fixed",
    training_fraction = obj$t,
    n_train_samples = obj$n_train_samples,
    alphabet_candidates = obj$alphabet_candidates,
    selected_alphabet = selected$alphabet_size,
    symbolic_code_width = .har_xsax_code_width(selected$alphabet_size),
    collision_floor = obj$collision_floor,
    collision_floor_reached = selected$collision_rate >= obj$collision_floor,
    collision_rate = selected$collision_rate,
    alphabet_trials = alphabet_trials,
    minimum_qtd = if (is.null(obj$qtd)) 2L else obj$qtd,
    selected_qtd = support,
    occupancy_model = occupancy,
    n_windows = length(words),
    n_unique_words = length(unique(words)),
    eligible_words = nrow(ranked$ranking),
    accepted_words = ranked$accepted_words,
    occurrences_before_nms = ranked$occurrences_before_nms,
    occurrences_after_nms = sum(detection$event)
  )
  detection
}
