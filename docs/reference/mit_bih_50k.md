# MIT-BIH Frozen 50,000-Observation Benchmark

Reproducible MIT-BIH Arrhythmia Database benchmark containing samples
50,001 through 100,000 from both leads of 39 independent subjects. The
collection has 78 named ECG series and corrected beat-event labels.

## Usage

``` r
data(mit_bih_50k)
```

## Format

A named list of 78 data frames with 50,000 rows each. Corrected event
references, raw annotations, sample indices, and subject identifiers are
preserved.

## Details

The package ships a 30-row miniature. Use `loadfulldata()` to download the
complete collection from [United](https://github.com/cefet-rj-dal/united).

## Examples

``` r
data(mit_bih_50k)
miniature <- mit_bih_50k[[1]]
summary(miniature$value)
```
