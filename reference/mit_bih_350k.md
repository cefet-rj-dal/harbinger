# MIT-BIH 350,000-Observation Motif Benchmark

Standardized medium-scale, motif-labeled real-signal benchmark
containing samples 1 through 350,000 from both leads of 39 independent
subjects (78 ECG series).

## Usage

``` r
data(mit_bih_350k)
```

## Format

A named list of 78 data frames with 350,000 rows each and the columns
`idx`, `value`, `event`, `seq`, `seqlen`, `sample`, `raw_event`,
`raw_seq`, `annotation_type`, and `subject`.

## Source

[doi:10.1109/51.932724](https://doi.org/10.1109/51.932724)

## Details

This package ships a 30-row miniature. Use
[`loadfulldata()`](https://cefet-rj-dal.github.io/harbinger/reference/loadfulldata.md)
to download the complete collection from
[cefet-rj-dal/united](https://github.com/cefet-rj-dal/united). Corrected
motif labels and raw source annotations are both preserved.

## References

Moody, G. B., & Mark, R. G. (2001). The impact of the MIT-BIH Arrhythmia
Database. IEEE Engineering in Medicine and Biology Magazine, 20(3),
45–50.

## Examples

``` r
data(mit_bih_350k)
summary(mit_bih_350k[[1]]$value)
#>     Min.  1st Qu.   Median     Mean  3rd Qu.     Max. 
#> -0.09500 -0.03875 -0.01000 -0.02017  0.00500  0.01000 
```
