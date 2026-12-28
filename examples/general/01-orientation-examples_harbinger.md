## Objective

The goal of this notebook is to present a complete Harbinger workflow: loading an example dataset, configuring the method used in the notebook, running the analysis, and interpreting the resulting outputs and plots.

## Method at a glance

This notebook provides quick end-to-end demonstrations of the default `harbinger()` pipeline across diverse datasets (multi-regime synthetic series, nonstationarity, global temperature monthly/yearly, multivariate, and weather). For each dataset we: fit the default pipeline, run detection, and plot detections over the series. The goal is to illustrate Harbinger's unified interface for anomalies, change points, and motifs, and how it builds on DAL Toolbox models.

## What you will do

- understand the purpose of the example and when the technique is useful
- follow the workflow from data loading to model fitting and detection
- inspect the evaluation outputs and the diagnostic plots produced by Harbinger








### Prepare the Example

This setup anchors the notebook in the specific series used to examine `harbinger()`. The semantic point is the one stated above: this notebook provides quick end-to-end demonstrations of the default `harbinger()` pipeline across diverse datasets (nonstationarity, global temperature monthly/yearly, multivariate, and weather), so the raw signal needs to be visible before any fitting step hides that structure behind model output.


``` r
source(url("https://raw.githubusercontent.com/cefet-rj-dal/harbinger/master/examples/seed.R"))
# Install Harbinger (only once, if needed)
#install.packages("harbinger")
```






``` r
# Load required packages
library(daltoolbox)
```

```
## Warning: pacote 'daltoolbox' foi compilado no R versão 4.5.3
```

```
## 
## Anexando pacote: 'daltoolbox'
```

```
## O seguinte objeto é mascarado por 'package:base':
## 
##     transform
```

``` r
library(harbinger) 
```





### Configure the Method

The choices below turn the central modeling idea into concrete parameters. They matter because this notebook provides quick end-to-end demonstrations of the default `harbinger()` pipeline across diverse datasets (nonstationarity, global temperature monthly/yearly, multivariate, and weather), so each argument controls how strongly the method will emphasize that pattern when it later produces workflow outputs.


``` r
# Load example datasets bundled with harbinger
data(examples_harbinger)
model <- harbinger()
```


``` r
# Example: multiregime synthetic time series (level/variance shifts, trend, seasonality, anomalies)
dataset <- examples_harbinger$multiregime
set_example_seed()
model <- fit(model, dataset$serie)
detection <- detect(model, dataset$serie)
har_plot(model, dataset$serie, detection, dataset$event)
```

![plot of chunk unnamed-chunk-4](fig/01-orientation-examples_harbinger/unnamed-chunk-4-1.png)


``` r
# Example: multiregime_trend_season (trend slope, amplitude/frequency shifts, contextual anomalies)
dataset <- examples_harbinger$multiregime_trend_season
set_example_seed()
model <- fit(model, dataset$serie)
detection <- detect(model, dataset$serie)
har_plot(model, dataset$serie, detection, dataset$event)
```

![plot of chunk unnamed-chunk-5](fig/01-orientation-examples_harbinger/unnamed-chunk-5-1.png)


``` r
# Example: multiregime_drift_volatility (gradual drift, volatility burst, abrupt drop)
dataset <- examples_harbinger$multiregime_drift_volatility
set_example_seed()
model <- fit(model, dataset$serie)
detection <- detect(model, dataset$serie)
har_plot(model, dataset$serie, detection, dataset$event)
```

![plot of chunk unnamed-chunk-6](fig/01-orientation-examples_harbinger/unnamed-chunk-6-1.png)


``` r
# Example: multiregime_motif_discord (two regimes with motifs and an injected discord)
dataset <- examples_harbinger$multiregime_motif_discord
set_example_seed()
model <- fit(model, dataset$serie)
detection <- detect(model, dataset$serie)
har_plot(model, dataset$serie, detection, dataset$event)
```

![plot of chunk unnamed-chunk-7](fig/01-orientation-examples_harbinger/unnamed-chunk-7-1.png)


``` r
# Example: multiregime_multivariate (three correlated sensors with regime shift and collective anomalies)
dataset <- examples_harbinger$multiregime_multivariate
set_example_seed()
model <- fit(model, dataset$serie)
detection <- detect(model, dataset$serie)
har_plot(model, dataset$serie, detection, dataset$event)
```

![plot of chunk unnamed-chunk-8](fig/01-orientation-examples_harbinger/unnamed-chunk-8-1.png)


``` r
# Example: nonstationarity time series
dataset <- examples_harbinger$nonstationarity
set_example_seed()
model <- fit(model, dataset$serie)
detection <- detect(model, dataset$serie)
har_plot(model, dataset$serie, detection, dataset$event)
```

![plot of chunk unnamed-chunk-9](fig/01-orientation-examples_harbinger/unnamed-chunk-9-1.png)




``` r
# Example: global temperature (yearly)
dataset <- examples_harbinger$global_temperature_yearly
set_example_seed()
model <- fit(model, dataset$serie)
detection <- detect(model, dataset$serie)
har_plot(model, dataset$serie, detection, dataset$event)
```

![plot of chunk unnamed-chunk-10](fig/01-orientation-examples_harbinger/unnamed-chunk-10-1.png)




``` r
# Example: global temperature (monthly)
dataset <- examples_harbinger$global_temperature_monthly
set_example_seed()
model <- fit(model, dataset$serie)
detection <- detect(model, dataset$serie)
har_plot(model, dataset$serie, detection, dataset$event)
```

![plot of chunk unnamed-chunk-11](fig/01-orientation-examples_harbinger/unnamed-chunk-11-1.png)




``` r
# Example: multidimensional time series
dataset <- examples_harbinger$multidimensional
set_example_seed()
model <- fit(model, dataset$serie)
detection <- detect(model, dataset$serie)
har_plot(model, dataset$serie, detection, dataset$event)
```

![plot of chunk unnamed-chunk-12](fig/01-orientation-examples_harbinger/unnamed-chunk-12-1.png)

``` r
set_example_seed()
model <- fit(model, dataset$x)
detection <- detect(model, dataset$x)
har_plot(model, dataset$x, detection, dataset$event)
```

![plot of chunk unnamed-chunk-12](fig/01-orientation-examples_harbinger/unnamed-chunk-12-2.png)




``` r
# Example: Seattle weekly temperature time series
dataset <- examples_harbinger$seattle_week
set_example_seed()
model <- fit(model, dataset$serie)
detection <- detect(model, dataset$serie)
har_plot(model, dataset$serie, detection, dataset$event)
```

![plot of chunk unnamed-chunk-13](fig/01-orientation-examples_harbinger/unnamed-chunk-13-1.png)




``` r
# Example: Seattle daily temperature time series
dataset <- examples_harbinger$seattle_daily
set_example_seed()
model <- fit(model, dataset$serie)
detection <- detect(model, dataset$serie)
har_plot(model, dataset$serie, detection, dataset$event)
```

![plot of chunk unnamed-chunk-14](fig/01-orientation-examples_harbinger/unnamed-chunk-14-1.png)

## References

- Ogasawara, E., Salles, R., Porto, F., Pacitti, E. Event Detection in Time Series. Springer, 2025. doi:10.1007/978-3-031-75941-3
- DAL Toolbox documentation: https://cefet-rj-dal.github.io/daltoolbox/
