#' @title LEMOD latent-encoding motif discovery
#' @description
#' Discovers motifs by encoding normalized sliding windows into a latent space
#' and applying the same adaptive symbolic backend used by XSAX. LEMOD accepts
#' any DAL-compatible encoder; its default is the analytically fitted PCA
#' autoencoder `daltoolboxdp::autoenc_pca_e()`.
#'
#' @details
#' LEMOD is one method with a configurable representation, not a collection of
#' separate detector classes. The default PCA encoder is a frozen tied linear
#' autoencoder executed by PyTorch after closed-form fitting. Iterative dense,
#' convolutional, recurrent, variational, or user-defined encoders can be
#' supplied through `autoencoder` and `autoencoder_args` without changing motif
#' selection. Normalization, encoder fitting, and empirical quantile breakpoints
#' use only the initial temporal training prefix.
#'
#' Resolution is selected as the largest candidate alphabet whose exact-word
#' collision rate reaches `collision_floor`. Recurrence support is the smallest
#' value whose expected number of false motifs under a Poisson occupancy model
#' is at most `false_motif_budget`.
#'
#' @param sw Integer. Input sliding-window length.
#' @param r Numeric in `(0,1)`. Compression ratio; the latent width is
#'   `round(sw * (1-r))`.
#' @param t Numeric in `(0,1]`. Initial temporal fraction used for training.
#' @param autoencoder Optional function. DAL-compatible encoder constructor.
#'   When `NULL` (default), uses `daltoolboxdp::autoenc_pca_e`.
#' @param autoencoder_args Named list passed to `autoencoder`. Use it, for
#'   example, to set `device = "cuda"` or iterative-training options.
#' @param latent_adapter Function applied to the encoder output. It must return
#'   a finite matrix with the configured latent width.
#' @param alphabet_candidates Integer vector evaluated from largest to smallest.
#' @param collision_floor Numeric in `[0,1)`. Minimum exact-word collision rate.
#' @param qtd Integer. Minimum recurrence support before calibration.
#' @param false_motif_budget Non-negative numeric occupancy budget.
#' @param exclusion_radius,nms_radius Non-negative temporal radii. `NULL`
#'   defaults to `sw`.
#' @param seed Integer seed forwarded to compatible iterative encoders.
#' @return An `hmo_lemod` object. `detect()` returns the common Harbinger table
#'   and attaches model-selection details as the `lemod_diagnostics` attribute.
#'
#' @examples
#' \dontrun{
#' data(examples_motifs)
#' serie <- examples_motifs$synthetic_motif$serie
#'
#' # Recommended configuration: PCA-initialized frozen linear autoencoder
#' model <- fit(hmo_lemod(sw = 30, r = 0.6), serie)
#' detection <- detect(model, serie)
#' attr(detection, "lemod_diagnostics")$selected_alphabet
#'
#' # The same LEMOD method with another compatible encoder
#' dense <- hmo_lemod(autoencoder = daltoolboxdp::autoenc_e,
#'                    autoencoder_args = list(epochs = 5))
#' }
#'
#' @references
#' - Baldi P, Hornik K (1989). Neural networks and principal component analysis:
#'   Learning from examples without local minima. Neural Networks 2(1), 53-58.
#'   doi:10.1016/0893-6080(89)90014-2
#' - Lin J, Keogh E, Lonardi S, Chiu B (2007). A symbolic representation of time series,
#'   with implications for streaming algorithms. Data Mining and Knowledge Discovery 15,
#'   107-144. doi:10.1007/s10618-007-0064-z
#' - Chao A (1984). Nonparametric estimation of the number of classes in a population.
#'   Scandinavian Journal of Statistics 11(4), 265-270.
#' - Ogasawara E, Salles R, Porto F, Pacitti E (2025). Event Detection in Time Series.
#'   Springer Nature Switzerland. doi:10.1007/978-3-031-75941-3
#'
#' @export
hmo_lemod <- function(sw = 30L, r = 0.6, t = 0.3,
                      autoencoder = NULL,
                      autoencoder_args = list(), latent_adapter = identity,
                      alphabet_candidates = 40:5, collision_floor = 0.10,
                      qtd = 2L, false_motif_budget = 10,
                      exclusion_radius = NULL, nms_radius = NULL,
                      seed = 42L) {
  if (!is.numeric(sw) || length(sw) != 1L || sw < 2L) {
    stop("sw must be an integer of at least two", call. = FALSE)
  }
  if (!is.numeric(r) || length(r) != 1L || r <= 0 || r >= 1) {
    stop("r must be in (0, 1)", call. = FALSE)
  }
  if (!is.numeric(t) || length(t) != 1L || t <= 0 || t > 1) {
    stop("t must be in (0, 1]", call. = FALSE)
  }
  if (is.null(autoencoder)) {
    if (!requireNamespace("daltoolboxdp", quietly = TRUE) ||
        !"autoenc_pca_e" %in% getNamespaceExports("daltoolboxdp")) {
      stop(
        "daltoolboxdp (>= 1.12.767) with autoenc_pca_e() is required for default hmo_lemod()",
        call. = FALSE
      )
    }
    autoencoder <- getExportedValue("daltoolboxdp", "autoenc_pca_e")
    autoencoder_name <- "daltoolboxdp::autoenc_pca_e"
  } else {
    autoencoder_name <- paste(deparse(substitute(autoencoder)), collapse = "")
  }
  if (!is.function(autoencoder) || !is.list(autoencoder_args) ||
      !is.function(latent_adapter)) {
    stop("autoencoder and latent_adapter must be functions and autoencoder_args a list",
         call. = FALSE)
  }
  candidates <- sort(unique(as.integer(alphabet_candidates)), decreasing = TRUE)
  invisible(lapply(candidates, .har_xsax_validate_alphabet))
  if (is.null(exclusion_radius)) exclusion_radius <- sw
  if (is.null(nms_radius)) nms_radius <- sw
  if (any(c(exclusion_radius, nms_radius) < 0)) {
    stop("exclusion and NMS radii must be non-negative", call. = FALSE)
  }
  obj <- harbinger()
  obj$sw <- as.integer(sw)
  obj$r <- as.numeric(r)
  obj$w <- as.integer(round(sw * (1 - r)))
  obj$t <- as.numeric(t)
  obj$autoencoder <- autoencoder
  obj$autoencoder_name <- autoencoder_name
  obj$autoencoder_args <- autoencoder_args
  obj$latent_adapter <- latent_adapter
  obj$alphabet_candidates <- candidates
  obj$collision_floor <- as.numeric(collision_floor)
  obj$qtd <- as.integer(qtd)
  obj$false_motif_budget <- as.numeric(false_motif_budget)
  obj$exclusion_radius <- as.integer(exclusion_radius)
  obj$nms_radius <- as.integer(nms_radius)
  obj$seed <- as.integer(seed)
  class(obj) <- append("hmo_lemod", class(obj))
  obj
}

.har_lemod_adapt_latent <- function(obj, latent) {
  latent <- as.matrix(obj$latent_adapter(as.matrix(latent)))
  if (ncol(latent) != obj$w || any(!is.finite(latent))) {
    stop("the autoencoder returned an incompatible latent representation",
         call. = FALSE)
  }
  latent
}

#' @exportS3Method fit hmo_lemod
fit.hmo_lemod <- function(obj, serie, ...) {
  if (is.null(serie)) stop("No data was provided for LEMOD fitting", call. = FALSE)
  obj <- obj$har_store_refs(obj, serie)
  if (length(obj$serie) < obj$sw) {
    stop("series length must be at least sw", call. = FALSE)
  }
  n_windows <- length(obj$serie) - obj$sw + 1L
  n_train_windows <- max(2L, min(n_windows, floor(n_windows * obj$t)))
  n_train_samples <- min(length(obj$serie), n_train_windows + obj$sw - 1L)
  training_samples <- data.frame(value = obj$serie[seq_len(n_train_samples)])
  obj$normalizer <- daltoolbox::fit(daltoolbox::zscore(), training_samples)
  normalized <- daltoolbox::transform(
    obj$normalizer, data.frame(value = obj$serie)
  )
  windows <- tspredit::ts_data(normalized, obj$sw)
  training_windows <- as.data.frame(
    windows[seq_len(n_train_windows), , drop = FALSE]
  )
  set.seed(obj$seed)
  common <- list(
    input_size = obj$sw, encoding_size = obj$w,
    seed = obj$seed, validation_strategy = "static",
    stopping_rule = "none", incremental = FALSE
  )
  obj$ae <- do.call(obj$autoencoder, utils::modifyList(common, obj$autoencoder_args))
  obj$ae <- daltoolbox::fit(obj$ae, training_windows)
  obj$encoder_class <- class(obj$ae)[[1L]]
  obj$latent_reference <- .har_lemod_adapt_latent(
    obj, daltoolbox::transform(obj$ae, training_windows)
  )
  obj$n_train_samples <- n_train_samples
  obj$n_train_windows <- n_train_windows
  obj
}

#' @exportS3Method detect hmo_lemod
detect.hmo_lemod <- function(obj, serie, ...) {
  if (missing(serie) || is.null(serie)) stop("No data was provided for LEMOD detection", call. = FALSE)
  if (is.null(obj$ae) || is.null(obj$latent_reference)) obj <- fit.hmo_lemod(obj, serie)
  obj <- obj$har_store_refs(obj, serie)
  normalized <- daltoolbox::transform(
    obj$normalizer, data.frame(value = obj$serie)
  )
  windows <- tspredit::ts_data(normalized, obj$sw)
  latent <- .har_lemod_adapt_latent(
    obj, daltoolbox::transform(obj$ae, as.data.frame(windows))
  )
  selection <- .har_xsax_select_alphabet(
    latent, obj$latent_reference, obj$alphabet_candidates,
    obj$collision_floor, fixed = FALSE
  )
  selected <- selection$selected
  occupancy <- .har_xsax_calibrate_support(
    selected$words, minimum_support = obj$qtd,
    false_motif_budget = obj$false_motif_budget
  )
  ranked <- .har_xsax_rank_motifs(
    selected$words, selected$symbols, occupancy$selected_qtd,
    obj$exclusion_radius, obj$nms_radius
  )
  events <- rep(FALSE, length(obj$serie))
  sequences <- rep(NA_character_, length(obj$serie))
  entropies <- rep(NA_real_, length(obj$serie))
  if (!is.null(ranked$motifs) && nrow(ranked$motifs)) events[ranked$motifs$i] <- TRUE
  sequences[seq_along(selected$words)] <- selected$words
  entropies[seq_along(ranked$entropy)] <- ranked$entropy
  detection <- obj$har_restore_refs(obj, anomalies = events)
  detection$type[detection$type == "anomaly"] <- "motif"
  detection$seq <- NA_character_
  detection$seqlen <- NA_integer_
  detection$entropy <- NA_real_
  detection$seq[obj$non_na] <- sequences
  detection$seqlen[detection$event] <- obj$sw
  detection$entropy[obj$non_na] <- entropies
  attr(detection, "lemod_diagnostics") <- list(
    method = "LEMOD",
    autoencoder = obj$autoencoder_name,
    encoder_class = obj$encoder_class,
    representation = if (inherits(obj$ae, "autoenc_pca_e")) "PCA" else "latent",
    input_window = obj$sw,
    latent_width = obj$w,
    training_fraction = obj$t,
    n_train_samples = obj$n_train_samples,
    n_train_windows = obj$n_train_windows,
    alphabet_candidates = obj$alphabet_candidates,
    selected_alphabet = selected$alphabet_size,
    symbolic_code_width = .har_xsax_code_width(selected$alphabet_size),
    collision_floor = obj$collision_floor,
    collision_floor_reached = selection$floor_reached,
    collision_rate = selected$collision_rate,
    alphabet_trials = selection$trials,
    minimum_qtd = obj$qtd,
    selected_qtd = occupancy$selected_qtd,
    occupancy_model = occupancy,
    n_windows = length(selected$words),
    n_unique_words = selected$n_unique_words,
    eligible_words = nrow(ranked$ranking),
    accepted_words = ranked$accepted_words,
    occurrences_before_nms = ranked$occurrences_before_nms,
    occurrences_after_nms = sum(detection$event)
  )
  detection
}
