# Anomaly detector based on ML regression

Trains a regression model to forecast the next value from a sliding
window and flags large prediction errors as anomalies. Uses DALToolbox
regressors.

Preconfigured statistical and machine-learning regressors are described
at <https://cefet-rj-dal.github.io/tspredit/> (e.g., `ts_elm`, `ts_mlp`,
`ts_rf`, `ts_svm`). Deep ++ regressors such as `ts_conv1d` and `ts_lstm`
are described at <https://cefet-rj-dal.github.io/daltoolboxdp/>.

When the wrapped regressor comes from `tspredit`, its
[`predict()`](https://rdrr.io/r/stats/predict.html) method may carry
auxiliary attributes in addition to the numeric forecast path. This
wrapper always materializes that result as a plain vector before
computing residuals.

## Usage

``` r
hanr_ml(model, sw_size = 15)
```

## Arguments

- model:

  A DALToolbox regression model.

- sw_size:

  Integer. Sliding window size.

## Value

`hanr_ml` object.

## References

- Hyndman RJ, Athanasopoulos G (2021). Forecasting: Principles and
  Practice. OTexts.

- Goodfellow I, Bengio Y, Courville A (2016). Deep Learning. MIT Press.

- Ogasawara, E., Salles, R., Porto, F., Pacitti, E. Event Detection in
  Time Series. 1st ed. Cham: Springer Nature Switzerland, 2025.
  doi:10.1007/978-3-031-75941-3

## Examples

``` r
library(daltoolbox)
library(tspredit)

# Load anomaly example data
data(examples_anomalies)

# Use a simple example
dataset <- examples_anomalies$point_anomaly
head(dataset)
#>       serie event
#> 1 1.0000000 FALSE
#> 2 0.9689124 FALSE
#> 3 0.8775826 FALSE
#> 4 0.7316889 FALSE
#> 5 0.5403023 FALSE
#> 6 0.3153224 FALSE

# Configure a time series regression model
model <- hanr_ml(tspredit::ts_elm(tspredit::ts_norm_gminmax(),
                   input_size=4, nhid=3, actfun="purelin"))

# Fit the model
model <- daltoolbox::fit(model, dataset$serie)

# Run detection
detection <- detect(model, dataset$serie)

# Show detected anomalies
print(detection[(detection$event),])
#>    idx event    type
#> 52  52  TRUE anomaly
```
