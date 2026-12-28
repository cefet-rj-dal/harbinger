# Evaluation of event detection (SoftED)

Soft evaluation of event detection using SoftED
<doi:10.48550/arXiv.2304.00439>. The metric assigns partial credit to
detections that fall within a tolerance window around the ground-truth
event.

## Usage

``` r
har_eval_soft(sw_size = 15)
```

## Arguments

- sw_size:

  Integer. Tolerance window size for soft matching.

## Value

`har_eval_soft` object.

## References

- Salles, R., Lima, J., Reis, M., Coutinho, R., Pacitti, E., Masseglia,
  F., Akbarinia, R., Chen, C., Garibaldi, J., Porto, F., Ogasawara, E.
  SoftED: Metrics for soft evaluation of time series event detection.
  Computers and Industrial Engineering, 2024.
  doi:10.1016/j.cie.2024.110728

- Salles R, Escobar L, Baroni L, Zorrilla R, Ziviani A, Kreischer V,
  Delicato F, Pires PF, Maia L, Coutinho R, Assis L, Ogasawara E (2020).
  Evaluating temporal bias in time series event detection methods.
  Information Sciences.

- Ogasawara, E., Salles, R., Porto, F., Pacitti, E. Event Detection in
  Time Series. 1st ed. Cham: Springer Nature Switzerland, 2025.
  doi:10.1007/978-3-031-75941-3

## Examples

``` r
library(daltoolbox)

# Load anomaly example data
data(examples_anomalies)

# Use the simple series
dataset <- examples_anomalies$point_anomaly
head(dataset)
#>       serie event
#> 1 1.0000000 FALSE
#> 2 0.9689124 FALSE
#> 3 0.8775826 FALSE
#> 4 0.7316889 FALSE
#> 5 0.5403023 FALSE
#> 6 0.3153224 FALSE

# Configure a change-point detector (GARCH)
model <- hcp_garch()

# Fit the detector
model <- fit(model, dataset$serie)

# Run detection
detection <- detect(model, dataset$serie)

# Show detected events
print(detection[(detection$event),])
#>    idx event        type
#> 50  50  TRUE changepoint

# Evaluate detections (SoftED)
evaluation <- evaluate(har_eval_soft(), detection$event, dataset$event)
print(evaluation$confMatrix)
#>           event      
#> detection TRUE  FALSE
#> TRUE      1     0    
#> FALSE     0     100  

# Plot the results
grf <- har_plot(model, dataset$serie, detection, dataset$event)
plot(grf)

```
