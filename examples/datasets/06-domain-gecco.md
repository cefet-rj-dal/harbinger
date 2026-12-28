## Objective

This notebook shows how to load the full `gecco` dataset with `loadfulldata()`, inspect how many series are available, verify whether the collection is univariate or multivariate, and plot the first signal with `har_plot()`.

## Method at a glance

The purpose here is exploratory orientation. Before modeling, the reader can confirm how the dataset object is organized and which column should be used as the first signal in a quick inspection. To keep the visualization readable, the plot shows at most the first 1000 observations of the first series.

## What you will do

- load the bundled `gecco` object and replace it with the full dataset
- count the available series in the collection
- inspect the signal columns present in the first series
- plot a didactic preview of the first available signal with its event labels








### Helper Functions



``` r
source(url("https://raw.githubusercontent.com/cefet-rj-dal/harbinger/master/examples/seed.R"))
library(harbinger)

dataset_summary <- function(x) {
  first_series <- x[[1]]
  meta_cols <- c("idx", "event", "type", "seq", "seqlen")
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







### Prepare the Example

This step expands the packaged `gecco` object to the full collection and reports the basic structure of the first series. The point is to confirm, on the actual object, which columns carry the signal and the event labels before any modeling choice is made.


``` r
data(gecco)
gecco <- loadfulldata(gecco)
gecco_info <- show_dataset(gecco, "gecco")
```

```
## Dataset: gecco 
## Number of series: 10 
## Dataset type: univariate 
## Signals in the first series: value 
## Column plotted with har_plot(): value 
## Plot preview length: 1000 observations
```







### Interpret the Result Visually

This preview is the practical check for the notebook: it shows what the first `gecco` signal actually looks like and how the labels are arranged on top of it. That is what the reader needs before deciding whether the collection is suitable for anomaly or event-detection experiments.


``` r
plot_dataset_preview(gecco_info)
```

![plot of chunk unnamed-chunk-3](fig/06-domain-gecco/unnamed-chunk-3-1.png)

### Companion Multivariate Benchmarks (`smd` and `psm`)

In addition to `gecco`, Harbinger bundles miniatures for the Server Machine Dataset (`smd`, 38 telemetry metrics) and Pooled Server Metrics (`psm`, 25 server metrics), both downloadable in full via `loadfulldata()`.


``` r
data(smd)
smd_info <- show_dataset(smd, "smd")
```

```
## Dataset: smd 
## Number of series: 1 
## Dataset type: univariate 
## Signals in the first series: value 
## Column plotted with har_plot(): value 
## Plot preview length: 30 observations
```

``` r
data(psm)
psm_info <- show_dataset(psm, "psm")
```

```
## Dataset: psm 
## Number of series: 1 
## Dataset type: univariate 
## Signals in the first series: value 
## Column plotted with har_plot(): value 
## Plot preview length: 30 observations
```

## References

- GECCO Challenge 2018 material for water-quality event detection.
- Su, Y., Zhao, Y., Niu, C., Liu, R., Sun, W., & Pei, D. (2019). Robust Anomaly Detection for Multivariate Time Series through Stochastic Recurrent Neural Network. KDD '19, 2828–2837. doi:10.1145/3292500.3330672
- Abdulaal, A., Liu, Z., & Lancewicki, T. (2021). Practical Approach to Asynchronous Multivariate Time Series Anomaly Detection and Localization. KDD '21, 2485–2494. doi:10.1145/3447548.3467174
- Ogasawara, E., Salles, R., Porto, F., Pacitti, E. Event Detection in Time Series. Springer, 2025. doi:10.1007/978-3-031-75941-3
