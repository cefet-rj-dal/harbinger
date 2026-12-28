# Motif discovery using Matrix Profile (Keogh++ STOMP)

Discovers repeated subsequences (motifs) using the canonical Keogh
Matrix Profile (STOMP) with optional Flatness Annotation Vector (Dau &
Keogh 2017, Matrix Profile V) to suppress trivial low-variance segments.

## Usage

``` r
hmo_mp(
  w = 4,
  qtd = 2,
  n_motifs = 1,
  n_neighbors = 10,
  radius = 3,
  annotation = TRUE
)
```

## Arguments

- w:

  Integer. Subsequence window size (must be \>= 4).

- qtd:

  Integer. Minimum number of occurrences to classify a motif group (\>=
  2).

- n_motifs:

  Integer. Maximum number of motif groups to extract (default 1).

- n_neighbors:

  Integer. Maximum extra occurrences gathered per motif group (default
  10).

- radius:

  Numeric. Radius multiplier around the motif pair distance (default 3).

- annotation:

  Logical. Apply Flatness Annotation Vector (Dau & Keogh 2017) when
  TRUE.

## Value

`hmo_mp` object.

## References

- Yeh CCM, Zhu Y, Ulanova L, Begum N, Ding Y, Dau HA, Silva DF, Mueen A,
  Keogh E (2016). Matrix Profile I: All Pairs Similarity Joins for Time
  Series. IEEE ICDM 2016. doi:10.1109/ICDM.2016.0179

- Zhu Y, Zimmerman Z, Senobari NS, Yeh CCM, Funning G, Mueen A, Brisk P,
  Keogh E (2016). Matrix Profile II: STOMP. IEEE ICDM 2016.
  doi:10.1109/ICDM.2016.0085

- Dau HA, Keogh E (2017). Matrix Profile V: A Generic Technique to
  Incorporate Domain Knowledge into Motif Discovery. ACM SIGKDD 2017.
  doi:10.1145/3097983.3097993

- Batista GEAPA, Keogh EJ, Tataw OM, de Souza VMA (2014). CID: an
  efficient complexity-invariant distance for time series. Data Mining
  and Knowledge Discovery, 28(3):634-669.

## Examples

``` r
library(daltoolbox)

# Load motif example data
data(examples_motifs)

# Use a simple sequence example
dataset <- examples_motifs$synthetic_motif
head(dataset)
#>       serie event
#> 1 1.0000000 FALSE
#> 2 0.9939124 FALSE
#> 3 0.9275826 FALSE
#> 4 0.8066889 FALSE
#> 5 0.6403023 FALSE
#> 6 0.4403224 FALSE

# Configure motif discovery via Matrix Profile
model <- hmo_mp(w = 4, qtd = 3)

# Fit the model
model <- fit(model, dataset$serie)

# Run detection
detection <- detect(model, dataset$serie)

# Show detected motifs
print(detection[(detection$event),])
#>    idx event  type seq seqlen
#> 19  19  TRUE motif   1      4
#> 44  44  TRUE motif   1      4
#> 69  69  TRUE motif   1      4
#> 94  94  TRUE motif   1      4
```
