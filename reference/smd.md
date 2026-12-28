# Server Machine Dataset (SMD – machine-1-1)

Multivariate server-monitoring anomaly detection benchmark from the
OmniAnomaly suite (entity `machine-1-1`) composed of 38 synchronized
telemetry metrics over 28,479 timestamps with binary anomaly segment
annotations. Pairs with
[`gecco`](https://cefet-rj-dal.github.io/harbinger/reference/gecco.md)
and [`psm`](https://cefet-rj-dal.github.io/harbinger/reference/psm.md)
for multivariate anomaly detection evaluation. Labels available: Yes.

## Usage

``` r
data(smd)
```

## Format

A named list of 38 data frames (`feature_01`–`feature_38`) with columns
`idx`, `value`, `event`, and `type`.

## Source

[OmniAnomaly Repository](https://github.com/NetManAIOps/OmniAnomaly)

## Details

This package ships a 30-row miniature. Use
[`loadfulldata()`](https://cefet-rj-dal.github.io/harbinger/reference/loadfulldata.md)
to download the complete collection from
[cefet-rj-dal/united](https://github.com/cefet-rj-dal/united).

## References

Su, Y., Zhao, Y., Niu, C., Liu, R., Sun, W., & Pei, D. (2019). Robust
Anomaly Detection for Multivariate Time Series through Stochastic
Recurrent Neural Network. In Proceedings of the 25th ACM SIGKDD
International Conference on Knowledge Discovery & Data Mining (KDD '19),
2828–2837.
[doi:10.1145/3292500.3330672](https://doi.org/10.1145/3292500.3330672)

## Examples

``` r
data(smd)
summary(smd[[1]]$value)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#> 0.07527 0.08602 0.08602 0.08495 0.08602 0.08602 
```
