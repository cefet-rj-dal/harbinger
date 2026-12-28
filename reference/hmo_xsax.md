# Adaptive XSAX motif discovery

Discovers repeated subsequences by selecting symbolic resolution from
exact word collisions and recurrence support from an occupancy model.
Preprocessing is fitted only on an initial temporal prefix. Supplying
both `a` and `qtd` reproduces the legacy fixed XSAX operating point.

## Usage

``` r
hmo_xsax(
  a = NULL,
  w = 12L,
  qtd = NULL,
  t = 0.3,
  alphabet_candidates = 40:5,
  collision_floor = 0.1,
  false_motif_budget = 10,
  exclusion_radius = w,
  nms_radius = w
)
```

## Arguments

- a:

  Optional integer. Fixed alphabet size. `NULL` (default) enables
  collision-based alphabet selection.

- w:

  Integer. Symbolic word/window size.

- qtd:

  Optional integer. Fixed minimum support. `NULL` (default) enables
  occupancy-budget calibration.

- t:

  Numeric. Fraction of the initial series used to fit normalization and
  empirical quantile breakpoints.

- alphabet_candidates:

  Integer vector evaluated from largest to smallest.

- collision_floor:

  Numeric in `[0,1)`. Minimum exact-word collision rate.

- false_motif_budget:

  Non-negative numeric. Maximum expected number of false recurrent words
  under the occupancy model.

- exclusion_radius, nms_radius:

  Non-negative integer temporal radii used for group exclusion and final
  non-maximum suppression. Defaults to `w`.

## Value

An `hmo_xsax` object.
[`detect()`](https://cefet-rj-dal.github.io/harbinger/reference/detect.md)
returns the common Harbinger table and attaches selection details as the
`xsax_diagnostics` attribute.

## Details

The adaptive procedure evaluates `alphabet_candidates` from the finest
to the coarsest resolution and retains the first alphabet whose
collision rate is at least `collision_floor`. It then estimates an
effective vocabulary with the singleton/doubleton estimator and chooses
the smallest recurrence support for which the expected number of false
motifs does not exceed `false_motif_budget`. Labels are never used
during fitting or selection.

[`trans_xsax()`](https://cefet-rj-dal.github.io/harbinger/reference/trans_xsax.md)
remains the symbolic encoding component. `hmo_xsax()` adds temporal
fitting, adaptive resolution, probabilistic support calibration, overlap
exclusion, and non-maximum suppression.

## References

- Lin J, Keogh E, Lonardi S, Chiu B (2007). A symbolic representation of
  time series, with implications for streaming algorithms. Data Mining
  and Knowledge Discovery 15, 107-144. doi:10.1007/s10618-007-0064-z

- Chao A (1984). Nonparametric estimation of the number of classes in a
  population. Scandinavian Journal of Statistics 11(4), 265-270.

- Ogasawara E, Salles R, Porto F, Pacitti E (2025). Event Detection in
  Time Series. Springer Nature Switzerland.
  doi:10.1007/978-3-031-75941-3

## Examples

``` r
library(daltoolbox)
data(examples_motifs)
serie <- examples_motifs$synthetic_motif$serie

# Canonical adaptive XSAX
model <- fit(hmo_xsax(w = 3), serie)
detection <- detect(model, serie)
attr(detection, "xsax_diagnostics")$selected_alphabet
#> [1] 40

# Backward-compatible fixed operating point
fixed <- fit(hmo_xsax(a = 37, w = 3, qtd = 3), serie)
detect(fixed, serie)
#> Warning: no non-missing arguments to min; returning Inf
#>     idx event  type    seq seqlen
#> 1     1 FALSE         <NA>      3
#> 2     2 FALSE         <NA>      3
#> 3     3 FALSE         <NA>      3
#> 4     4 FALSE         <NA>      3
#> 5     5 FALSE         <NA>      3
#> 6     6 FALSE         <NA>      3
#> 7     7 FALSE         <NA>      3
#> 8     8 FALSE         <NA>      3
#> 9     9 FALSE         <NA>      3
#> 10   10 FALSE         <NA>      3
#> 11   11 FALSE         <NA>      3
#> 12   12 FALSE         <NA>      3
#> 13   13 FALSE         <NA>      3
#> 14   14 FALSE         <NA>      3
#> 15   15 FALSE         <NA>      3
#> 16   16 FALSE         <NA>      3
#> 17   17 FALSE         <NA>      3
#> 18   18 FALSE         <NA>      3
#> 19   19 FALSE         <NA>      3
#> 20   20 FALSE         <NA>      3
#> 21   21 FALSE         <NA>      3
#> 22   22 FALSE         <NA>      3
#> 23   23 FALSE         <NA>      3
#> 24   24 FALSE         <NA>      3
#> 25   25  TRUE motif 0N0P0R      3
#> 26   26 FALSE         <NA>      3
#> 27   27 FALSE         <NA>      3
#> 28   28 FALSE         <NA>      3
#> 29   29 FALSE         <NA>      3
#> 30   30 FALSE         <NA>      3
#> 31   31 FALSE         <NA>      3
#> 32   32 FALSE         <NA>      3
#> 33   33 FALSE         <NA>      3
#> 34   34 FALSE         <NA>      3
#> 35   35 FALSE         <NA>      3
#> 36   36 FALSE         <NA>      3
#> 37   37 FALSE         <NA>      3
#> 38   38 FALSE         <NA>      3
#> 39   39 FALSE         <NA>      3
#> 40   40 FALSE         <NA>      3
#> 41   41 FALSE         <NA>      3
#> 42   42 FALSE         <NA>      3
#> 43   43 FALSE         <NA>      3
#> 44   44 FALSE         <NA>      3
#> 45   45 FALSE         <NA>      3
#> 46   46 FALSE         <NA>      3
#> 47   47 FALSE         <NA>      3
#> 48   48 FALSE         <NA>      3
#> 49   49 FALSE         <NA>      3
#> 50   50  TRUE motif 0N0P0R      3
#> 51   51 FALSE         <NA>      3
#> 52   52 FALSE         <NA>      3
#> 53   53 FALSE         <NA>      3
#> 54   54 FALSE         <NA>      3
#> 55   55 FALSE         <NA>      3
#> 56   56 FALSE         <NA>      3
#> 57   57 FALSE         <NA>      3
#> 58   58 FALSE         <NA>      3
#> 59   59 FALSE         <NA>      3
#> 60   60 FALSE         <NA>      3
#> 61   61 FALSE         <NA>      3
#> 62   62 FALSE         <NA>      3
#> 63   63 FALSE         <NA>      3
#> 64   64 FALSE         <NA>      3
#> 65   65 FALSE         <NA>      3
#> 66   66 FALSE         <NA>      3
#> 67   67 FALSE         <NA>      3
#> 68   68 FALSE         <NA>      3
#> 69   69 FALSE         <NA>      3
#> 70   70 FALSE         <NA>      3
#> 71   71 FALSE         <NA>      3
#> 72   72 FALSE         <NA>      3
#> 73   73 FALSE         <NA>      3
#> 74   74 FALSE         <NA>      3
#> 75   75  TRUE motif 0N0P0R      3
#> 76   76 FALSE         <NA>      3
#> 77   77 FALSE         <NA>      3
#> 78   78 FALSE         <NA>      3
#> 79   79 FALSE         <NA>      3
#> 80   80 FALSE         <NA>      3
#> 81   81 FALSE         <NA>      3
#> 82   82 FALSE         <NA>      3
#> 83   83 FALSE         <NA>      3
#> 84   84 FALSE         <NA>      3
#> 85   85 FALSE         <NA>      3
#> 86   86 FALSE         <NA>      3
#> 87   87 FALSE         <NA>      3
#> 88   88 FALSE         <NA>      3
#> 89   89 FALSE         <NA>      3
#> 90   90 FALSE         <NA>      3
#> 91   91 FALSE         <NA>      3
#> 92   92 FALSE         <NA>      3
#> 93   93 FALSE         <NA>      3
#> 94   94 FALSE         <NA>      3
#> 95   95 FALSE         <NA>      3
#> 96   96 FALSE         <NA>      3
#> 97   97 FALSE         <NA>      3
#> 98   98 FALSE         <NA>      3
#> 99   99 FALSE         <NA>      3
#> 100 100 FALSE         <NA>      3
#> 101 101 FALSE         <NA>      3
```
