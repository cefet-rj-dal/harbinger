test_that("MIT-BIH 50k miniature exposes the frozen benchmark contract", {
  data_env <- new.env(parent = emptyenv())
  utils::data("mit_bih_50k", package = "harbinger", envir = data_env)
  miniature <- data_env$mit_bih_50k

  expect_length(miniature, 1L)
  expect_named(miniature, "r102_V2")
  expect_equal(nrow(miniature[[1L]]), 30L)
  expect_named(
    miniature[[1L]],
    c(
      "idx", "value", "event", "seq", "seqlen", "sample", "raw_event",
      "raw_seq", "annotation_type", "subject"
    )
  )
  expect_identical(attr(miniature, "block_start"), 50001L)
  expect_identical(attr(miniature, "block_end"), 100000L)
  expect_identical(attr(miniature, "n_subjects"), 39L)
  expect_match(attr(miniature, "url"), "united.+mit_bih_50k\\.RData$")
})
