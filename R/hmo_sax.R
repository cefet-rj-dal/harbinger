#' @title Motif discovery using SAX
#' @description
#' Discovers repeated subsequences (motifs) using a Symbolic Aggregate approXimation
#' (SAX) representation <doi:10.1007/s10618-007-0064-z>. Subsequences are discretized
#' and grouped by symbolic words; frequently occurring words indicate motifs.
#'
#' @param a Integer. Alphabet size.
#' @param w Integer. Word/window size.
#' @param qtd Integer. Minimum number of occurrences to classify as a motif.
#' @return `hmo_sax` object.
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
#' # Configure SAX-based motif discovery
#' model <- hmo_sax(26, 3, 3)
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
#' - Lin J, Keogh E, Lonardi S, Chiu B (2007). A symbolic representation of time series,
#'   with implications for streaming algorithms. Data Mining and Knowledge Discovery 15,
#'   107-144. doi:10.1007/s10618-007-0064-z
#' - Ogasawara, E., Salles, R., Porto, F., Pacitti, E. Event Detection in Time Series. 1st ed.
#'   Cham: Springer Nature Switzerland, 2025. doi:10.1007/978-3-031-75941-3
#'
#' @export
hmo_sax <- function(a, w, qtd=2) {
  obj <- harbinger()
  if(!(is.numeric(a)&&(a>=1)&&(a<=26))) stop("alphabet must be between 1 and 26", call. = FALSE)
  obj$a <- a
  obj$w <- w
  obj$qtd <- qtd
  class(obj) <- append("hmo_sax", class(obj))
  return(obj)
}

comp_word_entropy <- function(str) {
  x <- strsplit(str, "^")
  x <- x[[1]]
  n <- length(x)
  x <- table(x)
  x <- x / n
  y <- 0
  for (i in 1:length(x)) {
    y <- y - x[i]*log(x[i],2)

  }
  return(y)
}

.har_sax_rank_motifs <- function(words, support, exclusion_radius) {
  counts <- table(words)
  eligible <- names(counts)[counts >= support]
  if (!length(eligible)) {
    return(data.frame(i = integer(), seq = character(), entropy = numeric(),
                      stringsAsFactors = FALSE))
  }

  # Preserve the historical floating-point entropy used for ranking ties, but
  # compute it once per eligible exact word instead of once per window.
  entropy <- vapply(eligible, comp_word_entropy, numeric(1L))
  ranking <- data.frame(
    seq = eligible,
    total_count = as.integer(counts[eligible]),
    entropy = unname(entropy),
    stringsAsFactors = FALSE
  )
  ranking <- ranking[
    order(-ranking$total_count, -ranking$entropy, method = "radix"),
    , drop = FALSE
  ]

  active <- words %in% ranking$seq
  occurrences <- split(
    which(active), factor(words[active], levels = ranking$seq), drop = FALSE
  )
  motif_parts <- list()
  for (index in seq_len(nrow(ranking))) {
    refs <- occurrences[[index]]
    refs <- refs[active[refs]]
    if (!length(refs)) next
    representatives <- refs[c(TRUE, diff(refs) != 1L)]
    if (length(representatives) >= support) {
      motif_parts[[length(motif_parts) + 1L]] <- data.frame(
        i = representatives,
        seq = words[representatives],
        entropy = ranking$entropy[[index]],
        stringsAsFactors = FALSE
      )
      for (offset in seq.int(-exclusion_radius, exclusion_radius)) {
        excluded <- refs + offset
        excluded <- excluded[excluded >= 1L & excluded <= length(active)]
        active[excluded] <- FALSE
      }
    }
  }
  if (length(motif_parts)) do.call(rbind, motif_parts) else {
    data.frame(i = integer(), seq = character(), entropy = numeric(),
               stringsAsFactors = FALSE)
  }
}

#'@importFrom stats na.omit
#'@importFrom stringr str_length
#'@importFrom stringr str_pad
#'@importFrom dplyr group_by
#'@importFrom dplyr summarise
#'@importFrom dplyr arrange
#'@importFrom dplyr select
#'@importFrom dplyr n
#'@importFrom dplyr desc
#'@exportS3Method detect hmo_sax
detect.hmo_sax <- function(obj, serie, ...) {
  i <- 0
  total_count <- 0
  # Validate input
  if(is.null(serie)) stop("No data was provided for computation", call. = FALSE)
  falsemotifs <- round(obj$w/2)

  # Normalize indexing and omit NAs
  obj <- obj$har_store_refs(obj, serie)

  # Transform series to SAX symbols
  tsax <- trans_sax(obj$a)
  tsax <- fit(tsax, obj$serie)
  tss <- daltoolbox::transform(tsax, obj$serie)

  tsw <- tspredit::ts_data(tss, obj$w)
  words <- .har_xsax_words(tsw)
  motifs <- .har_sax_rank_motifs(words, obj$qtd, falsemotifs)

  mots <- rep(FALSE, length(obj$serie))
  seqs <- rep(NA, length(obj$serie))
  if (nrow(motifs)) {
    mots[motifs$i] <- TRUE
    seqs[motifs$i] <- motifs$seq
  }

  # Restore detections to original indexing and tag motif info
  detection <- obj$har_restore_refs(obj, anomalies = mots)
  detection$seq <- NA
  detection$seqlen <- NA
  detection$type[detection$type=="anomaly"] <- "motif"
  detection$seq[obj$non_na] <- seqs
  detection$seqlen[obj$non_na] <- obj$w

  return(detection)
}


