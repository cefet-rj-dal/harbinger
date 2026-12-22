# Internal adaptive symbolic backend shared by XSAX and LEMOD.

.har_xsax_alphabet <- function() {
  strsplit("0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ", "", fixed = TRUE)[[1L]]
}

.har_xsax_validate_alphabet <- function(value) {
  if (!is.numeric(value) || length(value) != 1L || !is.finite(value) ||
      value != floor(value) || value < 2L) {
    stop("alphabet sizes must be integers of at least two", call. = FALSE)
  }
  as.integer(value)
}

.har_xsax_code_width <- function(alphabet_size) {
  alphabet_size <- .har_xsax_validate_alphabet(alphabet_size)
  base <- length(.har_xsax_alphabet())
  width <- 1L
  capacity <- base
  while (capacity < alphabet_size) {
    width <- width + 1L
    capacity <- capacity * base
  }
  width
}

.har_xsax_encode_index <- function(index, width) {
  alphabet <- .har_xsax_alphabet()
  base <- length(alphabet)
  value <- as.numeric(index)
  encoded <- rep(alphabet[[1L]], width)
  for (position in seq.int(width, 1L)) {
    encoded[[position]] <- alphabet[[value %% base + 1L]]
    value <- floor(value / base)
  }
  paste0(encoded, collapse = "")
}

.har_xsax_codebook <- function(alphabet_size) {
  alphabet_size <- .har_xsax_validate_alphabet(alphabet_size)
  width <- .har_xsax_code_width(alphabet_size)
  vapply(seq.int(0, alphabet_size - 1L), .har_xsax_encode_index,
         character(1L), width = width)
}

.har_xsax_word_entropy <- function(symbols) {
  symbols <- as.matrix(symbols)
  n_rows <- nrow(symbols)
  width <- ncol(symbols)
  if (!n_rows) return(numeric())
  if (width == 1L) return(rep(0, n_rows))

  # If a symbol occurs c times in a row, it contributes c * log2(c) to
  # sum(log2(count)).  Pairwise column comparisons obtain those counts without
  # creating one table/factor object per row.
  counts <- matrix(1L, nrow = n_rows, ncol = width)
  for (left in seq_len(width - 1L)) {
    for (right in seq.int(left + 1L, width)) {
      equal <- symbols[, left] == symbols[, right]
      counts[, left] <- counts[, left] + equal
      counts[, right] <- counts[, right] + equal
    }
  }
  log2(width) - rowSums(log2(counts)) / width
}

.har_xsax_prepare_breaks <- function(reference, candidates) {
  reference <- as.matrix(reference)
  candidates <- as.integer(candidates)
  prepared <- lapply(candidates, function(candidate) {
    vector("list", ncol(reference))
  })
  names(prepared) <- as.character(candidates)

  probabilities <- lapply(candidates, function(candidate) {
    seq(0, 1, length.out = candidate + 1L)[2L:candidate]
  })
  lengths <- vapply(probabilities, length, integer(1L))
  all_probabilities <- unlist(probabilities, use.names = FALSE)
  for (column in seq_len(ncol(reference))) {
    all_quantiles <- stats::quantile(
      reference[, column], probs = all_probabilities,
      na.rm = TRUE, names = FALSE, type = 8
    )
    start <- 1L
    for (index in seq_along(candidates)) {
      finish <- start + lengths[[index]] - 1L
      prepared[[index]][[column]] <- c(
        -Inf, unique(all_quantiles[start:finish]), Inf
      )
      start <- finish + 1L
    }
  }
  prepared
}

.har_xsax_discretize <- function(features, alphabet_size, reference,
                                  breaks_by_column = NULL) {
  alphabet_size <- .har_xsax_validate_alphabet(alphabet_size)
  features <- as.matrix(features)
  reference <- as.matrix(reference)
  if (!nrow(features) || !ncol(features) || ncol(reference) != ncol(features)) {
    stop("features and reference must be non-empty matrices with equal width",
         call. = FALSE)
  }
  bins <- matrix(NA_integer_, nrow(features), ncol(features))
  for (column in seq_len(ncol(features))) {
    breaks <- if (is.null(breaks_by_column)) {
      internal <- stats::quantile(
        reference[, column],
        probs = seq(0, 1, length.out = alphabet_size + 1L)[2L:alphabet_size],
        na.rm = TRUE, names = FALSE, type = 8
      )
      c(-Inf, unique(internal), Inf)
    } else {
      breaks_by_column[[column]]
    }
    bins[, column] <- cut(features[, column], breaks = breaks, labels = FALSE,
                          include.lowest = TRUE, right = FALSE)
  }
  symbols <- matrix(
    .har_xsax_codebook(alphabet_size)[bins],
    nrow = nrow(features), ncol = ncol(features)
  )
  if (anyNA(symbols)) {
    stop("symbolic discretization produced undefined values", call. = FALSE)
  }
  symbols
}

.har_xsax_words <- function(symbols) {
  symbols <- as.matrix(symbols)
  if (!nrow(symbols)) return(character())
  do.call(paste0, unname(as.data.frame(symbols, stringsAsFactors = FALSE)))
}

.har_xsax_select_alphabet <- function(features, reference, candidates,
                                       collision_floor, fixed = FALSE) {
  candidates <- sort(unique(as.integer(candidates)), decreasing = TRUE)
  if (!length(candidates)) stop("at least one alphabet candidate is required", call. = FALSE)
  invisible(lapply(candidates, .har_xsax_validate_alphabet))
  if (!is.numeric(collision_floor) || length(collision_floor) != 1L ||
      !is.finite(collision_floor) || collision_floor < 0 || collision_floor >= 1) {
    stop("collision_floor must be in [0, 1)", call. = FALSE)
  }
  trials <- vector("list", length(candidates))
  prepared_breaks <- .har_xsax_prepare_breaks(reference, candidates)
  selected <- NULL
  for (index in seq_along(candidates)) {
    alphabet_size <- candidates[[index]]
    symbols <- .har_xsax_discretize(
      features, alphabet_size, reference, prepared_breaks[[index]]
    )
    words <- .har_xsax_words(symbols)
    unique_words <- length(unique(words))
    selected <- list(
      alphabet_size = alphabet_size,
      symbols = symbols,
      words = words,
      n_windows = length(words),
      n_unique_words = unique_words,
      collision_rate = 1 - unique_words / length(words)
    )
    trials[[index]] <- data.frame(
      alphabet_size = alphabet_size,
      n_windows = length(words),
      n_unique_words = unique_words,
      collision_rate = selected$collision_rate
    )
    if (fixed || selected$collision_rate >= collision_floor) break
  }
  list(
    selected = selected,
    trials = do.call(rbind, trials[seq_len(index)]),
    floor_reached = selected$collision_rate >= collision_floor
  )
}

.har_xsax_calibrate_support <- function(words, minimum_support = 2L,
                                         false_motif_budget = 10) {
  if (!is.numeric(minimum_support) || length(minimum_support) != 1L ||
      minimum_support < 2L) {
    stop("minimum support must be at least two", call. = FALSE)
  }
  if (!is.numeric(false_motif_budget) || length(false_motif_budget) != 1L ||
      !is.finite(false_motif_budget) || false_motif_budget < 0) {
    stop("false_motif_budget must be non-negative", call. = FALSE)
  }
  counts <- table(words)
  singletons <- sum(counts == 1L)
  doubletons <- sum(counts == 2L)
  observed_vocabulary <- length(counts)
  effective_vocabulary <- if (doubletons > 0L) {
    observed_vocabulary + singletons^2 / (2 * doubletons)
  } else if (singletons > 0L) {
    observed_vocabulary + singletons * (singletons - 1) / 2
  } else {
    observed_vocabulary
  }
  lambda <- length(words) / effective_vocabulary
  selected_support <- as.integer(minimum_support)
  trials <- list()
  repeat {
    expected <- effective_vocabulary * stats::ppois(
      selected_support - 1L, lambda, lower.tail = FALSE
    )
    trials[[length(trials) + 1L]] <- data.frame(
      qtd = selected_support, expected_false_motifs = expected
    )
    if (expected <= false_motif_budget) break
    selected_support <- selected_support + 1L
    if (selected_support > length(words) + 1L) {
      stop("the false-motif budget could not be satisfied", call. = FALSE)
    }
  }
  list(
    observed_vocabulary = observed_vocabulary,
    singletons = singletons,
    doubletons = doubletons,
    effective_vocabulary = effective_vocabulary,
    lambda = lambda,
    false_motif_budget = false_motif_budget,
    selected_qtd = selected_support,
    expected_false_motifs = expected,
    trials = do.call(rbind, trials)
  )
}

.har_xsax_rank_motifs <- function(words, symbols, support,
                                   exclusion_radius, nms_radius) {
  entropy <- .har_xsax_word_entropy(symbols)
  counts <- table(words)
  eligible <- names(counts)[counts >= support]
  if (length(eligible)) {
    ranking <- data.frame(
      seq = eligible,
      total_count = as.integer(counts[eligible]),
      # Equal words have equal symbol rows and therefore equal entropy.
      entropy = entropy[match(eligible, words)],
      stringsAsFactors = FALSE
    )
    ranking <- ranking[
      order(-ranking$total_count, -ranking$entropy, method = "radix"),
      , drop = FALSE
    ]
  } else {
    ranking <- data.frame(
      seq = character(), total_count = integer(), entropy = numeric(),
      stringsAsFactors = FALSE
    )
  }

  active <- words %in% ranking$seq
  occurrences <- split(
    which(active),
    factor(words[active], levels = ranking$seq),
    drop = FALSE
  )
  motif_parts <- list()
  accepted_words <- 0L
  if (nrow(ranking)) for (index in seq_len(nrow(ranking))) {
    refs <- occurrences[[index]]
    refs <- refs[active[refs]]
    if (!length(refs)) next
    representatives <- refs[c(TRUE, diff(refs) != 1L)]
    if (length(representatives) >= support) {
      accepted_words <- accepted_words + 1L
      motif_parts[[length(motif_parts) + 1L]] <- data.frame(
        i = representatives,
        seq = words[representatives],
        entropy = entropy[representatives],
        stringsAsFactors = FALSE
      )
      for (offset in seq.int(-exclusion_radius, exclusion_radius)) {
        excluded <- refs + offset
        excluded <- excluded[excluded >= 1L & excluded <= length(active)]
        active[excluded] <- FALSE
      }
    }
  }
  motifs <- if (length(motif_parts)) do.call(rbind, motif_parts) else NULL
  occurrences_before_nms <- if (is.null(motifs)) 0L else nrow(motifs)
  if (!is.null(motifs) && nrow(motifs) && nms_radius > 0L) {
    keep <- logical(nrow(motifs))
    blocked <- logical(length(words))
    for (index in seq_len(nrow(motifs))) {
      position <- motifs$i[[index]]
      if (!blocked[[position]]) {
        keep[[index]] <- TRUE
        lower <- max(1L, position - nms_radius)
        upper <- min(length(blocked), position + nms_radius)
        blocked[lower:upper] <- TRUE
      }
    }
    motifs <- motifs[keep, , drop = FALSE]
  }
  list(
    motifs = motifs, entropy = entropy, ranking = ranking,
    accepted_words = accepted_words,
    occurrences_before_nms = occurrences_before_nms
  )
}
