legacy_sax_motifs <- function(serie, alphabet, width, support) {
  transformer <- fit(trans_sax(alphabet), serie)
  symbols <- daltoolbox::transform(transformer, serie)
  windows <- tspredit::ts_data(symbols, width)
  words <- apply(windows, 1L, function(value) paste(as.vector(value), collapse = ""))
  entropy <- vapply(words, comp_word_entropy, numeric(1L))
  candidates <- data.frame(
    i = seq_len(nrow(windows)), seq = words, entropy = entropy,
    stringsAsFactors = FALSE
  )
  ranking <- candidates |>
    dplyr::group_by(seq) |>
    dplyr::summarise(
      total_count = dplyr::n(), entropy = mean(entropy), .groups = "drop"
    ) |>
    dplyr::filter(total_count >= support) |>
    dplyr::arrange(dplyr::desc(total_count), dplyr::desc(entropy))
  candidates <- candidates[candidates$seq %in% ranking$seq, , drop = FALSE]
  motifs <- list()
  exclusion <- round(width / 2)
  if (nrow(ranking)) for (index in seq_len(nrow(ranking))) {
    motif <- candidates[candidates$seq == ranking$seq[[index]], , drop = FALSE]
    refs <- motif$i
    if (!length(refs)) next
    groups <- split(refs, cumsum(c(1L, diff(refs) != 1L)))
    representatives <- vapply(groups, min, numeric(1L))
    motif <- motif[motif$i %in% representatives, , drop = FALSE]
    if (length(representatives) >= support) {
      motifs[[length(motifs) + 1L]] <- motif
      excluded <- unlist(lapply(
        seq.int(-exclusion, exclusion), function(offset) refs + offset
      ), use.names = FALSE)
      candidates <- candidates[!candidates$i %in% excluded, , drop = FALSE]
    }
  }
  if (length(motifs)) do.call(rbind, motifs) else {
    data.frame(i = integer(), seq = character(), entropy = numeric())
  }
}

test_that("optimized SAX preserves legacy motif positions and words", {
  set.seed(2027)
  pattern <- sin(seq(0, 8 * pi, length.out = 401L)[-401L])
  serie <- rep(pattern, 5L) + stats::rnorm(2000L, sd = 0.03)
  expected <- legacy_sax_motifs(serie, 10L, 16L, 2L)

  detection <- detect(hmo_sax(10L, 16L, 2L), serie)
  actual <- detection[detection$event, c("idx", "seq")]
  expected <- expected[order(expected$i), c("i", "seq")]
  expect_identical(as.integer(actual$idx), as.integer(expected$i))
  expect_identical(as.character(actual$seq), as.character(expected$seq))
})
