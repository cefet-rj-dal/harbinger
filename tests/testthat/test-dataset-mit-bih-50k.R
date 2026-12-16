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
  expect_identical(attr(miniature, "n_events"), 13322L)
  expect_match(attr(miniature, "url"), "united.+mit_bih_50k\\.RData$")
})

test_that("MIT-BIH scale miniatures expose the standardized contracts", {
  contracts <- list(
    mit_bih_350k = c(block_end = 350000L, events = 92950L),
    mit_bih_650k = c(block_end = 650000L, events = 172732L)
  )
  for (name in names(contracts)) {
    data_env <- new.env(parent = emptyenv())
    utils::data(list = name, package = "harbinger", envir = data_env)
    miniature <- data_env[[name]]
    expect_length(miniature, 1L)
    expect_named(miniature, "r102_V2")
    expect_equal(nrow(miniature[[1L]]), 30L)
    expect_identical(attr(miniature, "block_start"), 1L)
    expect_identical(
      attr(miniature, "block_end"),
      unname(contracts[[name]][["block_end"]])
    )
    expect_identical(attr(miniature, "n_subjects"), 39L)
    expect_identical(
      attr(miniature, "n_events"),
      unname(contracts[[name]][["events"]])
    )
    expect_match(attr(miniature, "url"), paste0(name, "\\.RData$"))
  }
})
