test_that("adaptive XSAX reports its selected operating point", {
  pattern <- sin(seq(0, 2 * pi, length.out = 31L)[-31L])
  serie <- rep(pattern, 10L) + rep(seq(0, 0.01, length.out = 30L), 10L)
  detection <- detect(fit(hmo_xsax(w = 12L), serie), serie)
  diagnostics <- attr(detection, "xsax_diagnostics")
  expect_equal(diagnostics$alphabet_mode, "adaptive_collision")
  expect_equal(diagnostics$support_mode, "occupancy_budget")
  expect_gte(diagnostics$selected_alphabet, 5L)
  expect_lte(diagnostics$selected_alphabet, 40L)
  expect_gte(diagnostics$selected_qtd, 2L)
  expect_equal(nrow(detection), length(serie))
})

test_that("optimized XSAX primitives preserve symbolic semantics", {
  set.seed(2027)
  symbols <- matrix(
    sample(sprintf("%02d", 0:39), 2400L, replace = TRUE),
    ncol = 12L
  )
  reference_words <- apply(symbols, 1L, paste0, collapse = "")
  reference_entropy <- apply(symbols, 1L, function(row) {
    probabilities <- table(row) / length(row)
    -sum(probabilities * log2(probabilities))
  })
  expect_identical(.har_xsax_words(symbols), reference_words)
  expect_equal(.har_xsax_word_entropy(symbols), reference_entropy,
               tolerance = 1e-12)

  reference <- matrix(rnorm(6000L), ncol = 12L)
  features <- matrix(rnorm(2400L), ncol = 12L)
  candidates <- c(40L, 11L, 5L)
  prepared <- .har_xsax_prepare_breaks(reference, candidates)
  for (index in seq_along(candidates)) {
    direct <- .har_xsax_discretize(features, candidates[[index]], reference)
    cached <- .har_xsax_discretize(
      features, candidates[[index]], reference, prepared[[index]]
    )
    expect_identical(cached, direct)
  }
})

test_that("fixed XSAX remains available", {
  serie <- rep(c(0, 1, 0), 30L)
  model <- hmo_xsax(a = 37L, w = 3L, qtd = 3L)
  expect_equal(model$a, 37L)
  expect_equal(model$qtd, 3L)
  expect_s3_class(detect(model, serie), "data.frame")
})

test_that("LEMOD is one configurable class with PCA as default", {
  skip_if_not_installed("daltoolboxdp", minimum_version = "1.12.767")
  model <- hmo_lemod()
  expect_s3_class(model, "hmo_lemod")
  expect_identical(model$autoencoder, daltoolboxdp::autoenc_pca_e)
  expect_equal(model$w, 12L)
})

test_that("default LEMOD produces deterministic PCA diagnostics", {
  skip_on_cran()
  skip_if_not_installed("daltoolboxdp", minimum_version = "1.12.767")
  skip_if_not_installed("reticulate")
  skip_if_not(reticulate::py_module_available("pydaltoolboxdp"),
              "pydaltoolboxdp is unavailable in the reticulate environment")
  pattern <- sin(seq(0, 2 * pi, length.out = 31L)[-31L])
  serie <- rep(pattern, 10L) + rep(seq(0, 0.01, length.out = 30L), 10L)
  model <- fit(hmo_lemod(sw = 30L, r = 0.6), serie)
  detection <- detect(model, serie)
  diagnostics <- attr(detection, "lemod_diagnostics")
  expect_equal(diagnostics$method, "LEMOD")
  expect_equal(diagnostics$representation, "PCA")
  expect_equal(diagnostics$selected_qtd >= 2L, TRUE)
  expect_equal(nrow(detection), length(serie))
})
