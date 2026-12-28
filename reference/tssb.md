# Time Series Segmentation Benchmark (TSSB)

Real-world time series segmentation benchmark containing 75 labeled time
series with regime change points across sensor, biomedical, and human
activity domains.

## Usage

``` r
data(tssb)
```

## Format

A named list of 75 data frames with columns `idx`, `value`, `event`, and
`type`.

## Source

[doi:10.1007/s10618-023-00923-x](https://doi.org/10.1007/s10618-023-00923-x)

## Details

This package ships a 30-row miniature. Use
[`loadfulldata()`](https://cefet-rj-dal.github.io/harbinger/reference/loadfulldata.md)
to download the complete collection from
[cefet-rj-dal/united](https://github.com/cefet-rj-dal/united).

## References

Ermshaus, A., Schäfer, P., & Leser, U. (2023). ClaSP: parameter-free
time series segmentation. Data Mining and Knowledge Discovery, 37,
1262–1300.

## Examples

``` r
data(tssb)
summary(tssb[[1]]$value)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#> -1.4209 -0.6423  0.1114  0.1374  0.9775  1.6811 
```
