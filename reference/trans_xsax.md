# XSAX transformation

Encoding component of XSAX. The transformation z-normalizes numeric
values, partitions them with empirical quantiles, and maps bin ranks to
fixed-width base-36 codes. The code width expands when `alpha > 36`, so
concatenated symbols remain unambiguous at larger resolutions.

XSAX motif discovery additionally adapts alphabet resolution and
recurrence support to the observed word vocabulary. Supplying `alpha`
here creates one configured symbolic representation rather than the
complete adaptive method.

## Usage

``` r
trans_xsax(alpha)
```

## Arguments

- alpha:

  Integer. Configured alphabet size (at least 2).

## Value

A `trans_xsax` transformer object.

## References

- Lin J, Keogh E, Lonardi S, Chiu B (2007). A symbolic representation of
  time series, with implications for streaming algorithms. Data Mining
  and Knowledge Discovery 15, 107-144. doi:10.1007/s10618-007-0064-z

- Ogasawara, E., Salles, R., Porto, F., Pacitti, E. Event Detection in
  Time Series. 1st ed. Cham: Springer Nature Switzerland, 2025.
  doi:10.1007/978-3-031-75941-3

## See also

trans_sax

## Examples

``` r
library(daltoolbox)
vector <- 1:52
model <- trans_xsax(alpha = 36)
model <- fit(model, vector)
xvector <- transform(model, vector)
print(xvector)
#>  [1] "0" "0" "1" "2" "2" "3" "4" "4" "5" "6" "7" "7" "8" "9" "9" "A" "B" "B" "C"
#> [20] "D" "E" "E" "F" "G" "G" "H" "I" "J" "J" "K" "L" "L" "M" "N" "N" "O" "P" "Q"
#> [39] "Q" "R" "S" "S" "T" "U" "V" "V" "W" "X" "X" "Y" "Z" "Z"
```
