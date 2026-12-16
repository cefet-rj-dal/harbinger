# MIT-BIH 650,000-Observation Motif Benchmark

Standardized full-record, motif-labeled real-signal benchmark containing
650,000 samples from both leads of 39 independent subjects (78 ECG series).

## Usage

``` r
data(mit_bih_650k)
```

## Details

The package ships a 30-row miniature. Use `loadfulldata()` to download the
complete collection from [United](https://github.com/cefet-rj-dal/united).
Corrected motif labels and raw source annotations are both preserved.

## Examples

``` r
data(mit_bih_650k)
summary(mit_bih_650k[[1]]$value)
```
