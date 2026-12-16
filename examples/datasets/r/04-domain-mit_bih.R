source(url("https://raw.githubusercontent.com/cefet-rj-dal/harbinger/master/examples/seed.R"))
library(harbinger)

dataset_summary <- function(x) {
  first_series <- x[[1]]
  meta_cols <- c(
    "idx", "event", "type", "seq", "seqlen", "sample", "raw_event",
    "raw_seq", "annotation_type", "subject"
  )
  signal_cols <- setdiff(names(first_series), meta_cols)
  dataset_type <- if ("value" %in% names(first_series) || length(signal_cols) == 1) "univariate" else "multivariate"
  plot_column <- if ("value" %in% names(first_series)) "value" else signal_cols[1]

  list(
    n_series = length(x),
    dataset_type = dataset_type,
    signal_cols = signal_cols,
    plot_column = plot_column,
    preview_size = min(1000, nrow(first_series)),
    first_series = first_series
  )
}

show_dataset <- function(x, name) {
  info <- dataset_summary(x)
  cat("Dataset:", name, "\n")
  cat("Number of series:", info$n_series, "\n")
  cat("Dataset type:", info$dataset_type, "\n")
  cat("Signals in the first series:", paste(info$signal_cols, collapse = ", "), "\n")
  cat("Column plotted with har_plot():", info$plot_column, "\n")
  cat("Plot preview length:", info$preview_size, "observations\n")
  invisible(info)
}

plot_dataset_preview <- function(info) {
  preview <- info$first_series[seq_len(info$preview_size), , drop = FALSE]
  har_plot(
    harbinger(),
    preview[[info$plot_column]],
    event = preview$event
  )
}

data(mit_bih_50k)
mit_bih_50k <- loadfulldata(mit_bih_50k)
stopifnot(
  length(mit_bih_50k) == 78L,
  length(unique(vapply(mit_bih_50k, function(x) x$subject[[1L]], character(1)))) == 39L,
  all(vapply(mit_bih_50k, nrow, integer(1)) == 50000L)
)
mit_50k_info <- show_dataset(mit_bih_50k, "mit_bih_50k")

plot_dataset_preview(mit_50k_info)

data(mit_bih_350k)
stopifnot(attr(mit_bih_350k, "block_end") == 350000L, attr(mit_bih_350k, "n_events") == 92950L)
mit_350k_info <- show_dataset(mit_bih_350k, "mit_bih_350k")

plot_dataset_preview(mit_350k_info)

data(mit_bih_650k)
stopifnot(attr(mit_bih_650k, "block_end") == 650000L, attr(mit_bih_650k, "n_events") == 172732L)
mit_650k_info <- show_dataset(mit_bih_650k, "mit_bih_650k")

plot_dataset_preview(mit_650k_info)

data(mit_bih_V2)
mit_bih_V2 <- loadfulldata(mit_bih_V2)
mit_v2_info <- show_dataset(mit_bih_V2, "mit_bih_V2")

plot_dataset_preview(mit_v2_info)
