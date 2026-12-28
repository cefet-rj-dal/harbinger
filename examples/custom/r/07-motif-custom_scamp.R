source(url("https://raw.githubusercontent.com/cefet-rj-dal/harbinger/master/examples/seed.R"))
# Install once in the Python environment used by reticulate:
# reticulate::py_install("pyscamp", pip = TRUE)
# For an official GPU build, use conda-forge instead:
# conda install -c conda-forge pyscamp-gpu

library(daltoolbox)
library(harbinger)
library(reticulate)

import_pyscamp_custom <- function() {
  tryCatch(
    reticulate::import("pyscamp", delay_load = FALSE),
    error = function(first_error) {
      if (.Platform$OS.type != "windows") stop(first_error)
      dll_dir <- Sys.getenv("SCAMP_DLL_DIR", unset = "C:/Strawberry/c/bin")
      if (!dir.exists(dll_dir)) stop(first_error)
      dll_dir <- normalizePath(dll_dir, winslash = "/", mustWork = TRUE)
      reticulate::py_run_string(sprintf(
        "import os\n_scamp_dll_handle = os.add_dll_directory(r'%s')", dll_dir
      ))
      reticulate::import("pyscamp", delay_load = FALSE)
    }
  )
}

hmo_scamp_custom <- function(w = 15, use_gpu = FALSE, threads = 0L) {
  if (w < 4) stop("w must be at least 4", call. = FALSE)
  obj <- harbinger()
  obj$w <- as.integer(w)
  obj$use_gpu <- isTRUE(use_gpu)
  obj$threads <- as.integer(threads)
  class(obj) <- append("hmo_scamp_custom", class(obj))
  obj
}

detect.hmo_scamp_custom <- function(obj, serie, ...) {
  n <- length(serie)
  non_na <- which(!is.na(serie))
  clean <- as.numeric(stats::na.omit(serie))
  if (length(clean) < obj$w) {
    stop("w must not exceed the non-missing series length", call. = FALSE)
  }

  scamp <- import_pyscamp_custom()
  if (obj$use_gpu && !isTRUE(scamp$gpu_supported())) {
    stop("use_gpu=TRUE, but this pyscamp build has no GPU support", call. = FALSE)
  }
  np <- reticulate::import("numpy", delay_load = FALSE)
  x <- np$array(clean, dtype = "float64")
  if (obj$use_gpu) {
    result <- scamp$selfjoin(
      x, obj$w, pearson = FALSE, precision = "double", gpus = list(0L)
    )
  } else if (obj$threads > 0L) {
    result <- scamp$selfjoin(
      x, obj$w, pearson = FALSE, precision = "double",
      gpus = list(), threads = obj$threads
    )
  } else {
    result <- scamp$selfjoin(
      x, obj$w, pearson = FALSE, precision = "double", gpus = list()
    )
  }

  profile <- as.numeric(result[[1]])
  profile_index <- as.integer(result[[2]])
  valid <- is.finite(profile) & profile_index >= 0L
  if (!any(valid)) stop("SCAMP did not return a finite motif pair", call. = FALSE)
  first <- which.min(ifelse(valid, profile, Inf))
  second <- profile_index[first] + 1L # NumPy indices are zero-based.

  event_clean <- rep(FALSE, length(clean))
  event_clean[c(first, second)] <- TRUE
  detection <- data.frame(
    idx = seq_len(n), event = FALSE, type = "",
    seq = NA_character_, seqlen = NA_integer_
  )
  detection$event[non_na] <- event_clean
  detection$type[detection$event] <- "motif"
  detection$seq[detection$event] <- "motif_1"
  detection$seqlen[detection$event] <- obj$w
  attr(detection, "matrix_profile") <- profile
  attr(detection, "matrix_profile_index") <- profile_index
  detection
}

data(examples_motifs)
dataset <- examples_motifs$synthetic_motif

model <- hmo_scamp_custom(w = 15, use_gpu = FALSE, threads = 2L)
detection <- detect(model, dataset$serie)
print(detection[detection$event, ])
har_plot(model, dataset$serie, detection, dataset$event)
