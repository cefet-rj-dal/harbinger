# Pooled Server Metrics (PSM)

Multivariate server-monitoring anomaly detection benchmark collected
internally at eBay across 25 synchronized server metrics over 87,841
test timestamps with binary anomaly labels. Pairs with
[`gecco`](https://cefet-rj-dal.github.io/harbinger/reference/gecco.md)
and [`smd`](https://cefet-rj-dal.github.io/harbinger/reference/smd.md)
for multivariate anomaly detection evaluation. Labels available: Yes.

## Usage

``` r
data(psm)
```

## Format

A named list of 25 data frames (`feature_0`–`feature_24`) with columns
`idx`, `value`, `event`, and `type`.

## Source

[RANSynCoders Repository](https://github.com/eBay/RANSynCoders)

## Details

This package ships a 30-row miniature. Use
[`loadfulldata()`](https://cefet-rj-dal.github.io/harbinger/reference/loadfulldata.md)
to download the complete collection from
[cefet-rj-dal/united](https://github.com/cefet-rj-dal/united).

## References

Abdulaal, A., Liu, Z., & Lancewicki, T. (2021). Practical Approach to
Asynchronous Multivariate Time Series Anomaly Detection and
Localization. In Proceedings of the 27th ACM SIGKDD Conference on
Knowledge Discovery & Data Mining (KDD '21), 2485–2494.
[doi:10.1145/3447548.3467174](https://doi.org/10.1145/3447548.3467174)

## Examples

``` r
data(psm)
summary(psm[[1]]$value)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>  0.7754  0.7758  0.7763  0.7761  0.7764  0.7766 
```
