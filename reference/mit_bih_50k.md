# MIT-BIH Frozen 50,000-Observation Benchmark

Reproducible MIT-BIH Arrhythmia Database benchmark containing samples
50,001 through 100,000 from both leads of 39 independent subjects. The
collection has 78 named ECG series and corrected beat-event labels.

## Usage

``` r
data(mit_bih_50k)
```

## Format

A named list of 78 data frames. Each data frame contains 50,000 rows and
the columns `idx`, `value`, `event`, `seq`, `seqlen`, `sample`,
`raw_event`, `raw_seq`, `annotation_type`, and `subject`.

## Source

[doi:10.1109/51.932724](https://doi.org/10.1109/51.932724)

## Details

This package ships a 30-row miniature of the first series. Use
[`loadfulldata()`](https://cefet-rj-dal.github.io/harbinger/reference/loadfulldata.md)
to download the complete collection from
[cefet-rj-dal/united](https://github.com/cefet-rj-dal/united). The
`event` and `seq` columns contain beat annotations corrected for the
historical zero-/one-based sample offset. The `raw_event`, `raw_seq`,
and `annotation_type` columns preserve the source annotations.

## References

MIT-BIH Arrhythmia Database (MIT-BIH). See also: Moody, G. B., & Mark,
R. G. (2001). The impact of the MIT-BIH Arrhythmia Database. IEEE
Engineering in Medicine and Biology Magazine, 20(3), 45–50.

## Examples

``` r
data(mit_bih_50k)
miniature <- mit_bih_50k[[1]]
summary(miniature$value)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>  0.1050  0.1350  0.1475  0.1443  0.1550  0.1700 
```
