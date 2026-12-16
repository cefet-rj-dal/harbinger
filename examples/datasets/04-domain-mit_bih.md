## Objective

This notebook presents a standardized, motif-labeled real-signal benchmark at 50k, 350k, and 650k scales. The original V2 collection remains as a historical example.

## Method at a glance

The three benchmark objects share the same 78 ECG series and 39 independent subjects. To keep the plots readable, each preview is restricted to at most the first 1000 observations.

## What you will do

- load the 50k scientific benchmark and the 350k/650k scale benchmarks
- inspect the retained historical V2 example
- count how many series are available in each object
- inspect the signal columns and sequence metadata in the first series
- plot a shorter preview of the first signal together with the labeled events








### Helper Functions



``` r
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
```

### mit_bih_50k

`mit_bih_50k` fixes the inclusive source interval from sample 50,001 to
100,000. Its event reference contains beat annotations corrected by one sample;
the raw annotations remain available in separate columns.


``` r
data(mit_bih_50k)
mit_bih_50k <- loadfulldata(mit_bih_50k)
stopifnot(
  length(mit_bih_50k) == 78L,
  length(unique(vapply(mit_bih_50k, function(x) x$subject[[1L]], character(1)))) == 39L,
  all(vapply(mit_bih_50k, nrow, integer(1)) == 50000L)
)
mit_50k_info <- show_dataset(mit_bih_50k, "mit_bih_50k")
```

```
## Dataset: mit_bih_50k
## Number of series: 78
## Dataset type: univariate
## Signals in the first series: value
## Column plotted with har_plot(): value
## Plot preview length: 1000 observations
```


``` r
plot_dataset_preview(mit_50k_info)
```

![plot of chunk unnamed-chunk-3](fig/04-domain-mit_bih/unnamed-chunk-3-1.png)

### mit_bih_350k







``` r
data(mit_bih_350k)
stopifnot(attr(mit_bih_350k, "block_end") == 350000L, attr(mit_bih_350k, "n_events") == 92950L)
mit_350k_info <- show_dataset(mit_bih_350k, "mit_bih_350k")
```

```
## Dataset: mit_bih_350k
## Number of series: 1
## Dataset type: univariate 
## Signals in the first series: value 
## Column plotted with har_plot(): value 
## Plot preview length: 30 observations
```






``` r
plot_dataset_preview(mit_350k_info)
```

![plot of chunk unnamed-chunk-5](fig/04-domain-mit_bih/unnamed-chunk-5-1.png)


``` r
mit_bih_350k_full <- loadfulldata(mit_bih_350k)
```

### mit_bih_650k







``` r
data(mit_bih_650k)
stopifnot(attr(mit_bih_650k, "block_end") == 650000L, attr(mit_bih_650k, "n_events") == 172732L)
mit_650k_info <- show_dataset(mit_bih_650k, "mit_bih_650k")
```

```
## Dataset: mit_bih_650k
## Number of series: 1
## Dataset type: univariate 
## Signals in the first series: value 
## Column plotted with har_plot(): value 
## Plot preview length: 30 observations
```






``` r
plot_dataset_preview(mit_650k_info)
```

![plot of chunk unnamed-chunk-8](fig/04-domain-mit_bih/unnamed-chunk-8-1.png)


``` r
mit_bih_650k_full <- loadfulldata(mit_bih_650k)
```

### mit_bih_V2







``` r
data(mit_bih_V2)
mit_bih_V2 <- loadfulldata(mit_bih_V2)
mit_v2_info <- show_dataset(mit_bih_V2, "mit_bih_V2")
```

```
## Dataset: mit_bih_V2 
## Number of series: 4 
## Dataset type: univariate 
## Signals in the first series: value 
## Column plotted with har_plot(): value 
## Plot preview length: 1000 observations
```






``` r
plot_dataset_preview(mit_v2_info)
```

![plot of chunk unnamed-chunk-11](fig/04-domain-mit_bih/unnamed-chunk-11-1.png)

## References

- Moody, G. B., Mark, R. G. (2001). The impact of the MIT-BIH Arrhythmia Database.
- Ogasawara, E., Salles, R., Porto, F., Pacitti, E. Event Detection in Time Series. Springer, 2025. doi:10.1007/978-3-031-75941-3
