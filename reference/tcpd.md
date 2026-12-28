# Turing Change Point Dataset (TCPD)

Real-world change-point detection benchmark from the Alan Turing
Institute containing 32 publicly redistributed time series across
economics, finance, climate, web, and sensor domains with consensus
human expert annotations (\>= 2 annotators).

## Usage

``` r
data(tcpd)
```

## Format

A named list of 32 data frames with columns `idx`, `value`, `event`, and
`type`.

## Source

[TCPD Repository](https://github.com/alan-turing-institute/TCPD)

## Details

This package ships a 30-row miniature. Use
[`loadfulldata()`](https://cefet-rj-dal.github.io/harbinger/reference/loadfulldata.md)
to download the complete collection from
[cefet-rj-dal/united](https://github.com/cefet-rj-dal/united).

## References

van den Burg, G. J. J., & Williams, C. K. I. (2020). An Evaluation of
Change Point Detection Algorithms. arXiv:2003.06222.

## Examples

``` r
data(tcpd)
summary(tcpd[[1]]$value)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>   7.257   7.317   7.360   7.514   7.720   8.091 
```
