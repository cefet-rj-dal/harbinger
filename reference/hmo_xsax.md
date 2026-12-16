# Motif discovery at a configured XSAX operating point

Discovers repeated subsequences using the XSAX symbolic representation.
XSAX is an adaptive motif-discovery method: its canonical workflow fits
preprocessing on a temporal training prefix and selects alphabet
resolution and recurrence support from the observed symbolic vocabulary.
This constructor preserves the original fixed operating point, specified
by `a`, `w`, and `qtd`, for backward compatibility and controlled
ablations.

[`trans_xsax()`](https://cefet-rj-dal.github.io/harbinger/reference/trans_xsax.md)
is the extensible-alphabet encoding component. It is not, by itself, the
complete adaptive motif-discovery method.

## Usage

``` r
hmo_xsax(a, w, qtd)
```

## Arguments

- a:

  Integer. Configured alphabet size.

- w:

  Integer. Word/window size.

- qtd:

  Integer. Configured minimum number of occurrences.

## Value

`hmo_xsax` object.

## References

- Lin J, Keogh E, Lonardi S, Chiu B (2007). A symbolic representation of
  time series, with implications for streaming algorithms. Data Mining
  and Knowledge Discovery 15, 107-144. doi:10.1007/s10618-007-0064-z

- Ogasawara, E., Salles, R., Porto, F., Pacitti, E. Event Detection in
  Time Series. 1st ed. Cham: Springer Nature Switzerland, 2025.
  doi:10.1007/978-3-031-75941-3

## Examples

``` r
library(daltoolbox)

# Load motif example data
data(examples_motifs)

# Use a simple sequence example
dataset <- examples_motifs$simple
head(dataset)
#>       serie event
#> 1 1.0000000 FALSE
#> 2 0.9939124 FALSE
#> 3 0.9275826 FALSE
#> 4 0.8066889 FALSE
#> 5 0.6403023 FALSE
#> 6 0.4403224 FALSE

# Configure a fixed XSAX operating point
model <- hmo_xsax(37, 3, 3)

# Fit the model
model <- fit(model, dataset$serie)

# Run detection
detection <- detect(model, dataset$serie)

# Show detected motifs
print(detection[(detection$event),])
#>    idx event  type    seq seqlen
#> 25  25  TRUE motif 0N0P0R      3
#> 50  50  TRUE motif 0N0P0R      3
#> 75  75  TRUE motif 0N0P0R      3
```
