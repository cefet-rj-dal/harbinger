# Binary Segmentation (BinSeg)

Multi-change-point detection via Binary Segmentation on Gaussian
mean/variance profile log-likelihood.

## Usage

``` r
hcp_binseg(Q = 2)
```

## Arguments

- Q:

  Integer. Maximum number of change points to search for.

## Value

`hcp_binseg` object.

## Details

Binary Segmentation recursively partitions the series around the largest
detected change until a maximum number of change points or stopping
criterion is met. This is a fast heuristic widely used in practice.

## References

- Scott AJ, Knott M (1974). A cluster analysis method for grouping means
  in the analysis of variance. Biometrics, 30(3):507-512.

- Vostrikova L (1981). Detecting "disorder" in multidimensional random
  processes. Soviet Mathematics Doklady, 24, 55–59.

- Killick R, Fearnhead P, Eckley IA (2012). Optimal detection of
  changepoints with a linear computational cost. JASA,
  107(500):1590–1598.
  [context](https://dplyr.tidyverse.org/reference/context.html)

## Examples

``` r
library(daltoolbox)

# Load change-point example data
data(examples_changepoints)

# Use a simple example
dataset <- examples_changepoints$simple
head(dataset)
#>   serie event
#> 1  0.00 FALSE
#> 2  0.25 FALSE
#> 3  0.50 FALSE
#> 4  0.75 FALSE
#> 5  1.00 FALSE
#> 6  1.25 FALSE

# Configure the BinSeg detector
model <- hcp_binseg()

# Fit the detector (no-op for BinSeg)
model <- fit(model, dataset$serie)

# Run detection
detection <- detect(model, dataset$serie)

# Show detected change points
print(detection[(detection$event),])
#>    idx event        type
#> 20  20  TRUE changepoint
#> 84  84  TRUE changepoint
```
