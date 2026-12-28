# LEMOD latent-encoding motif discovery

Discovers motifs by encoding normalized sliding windows into a latent
space and applying the same adaptive symbolic backend used by XSAX.
LEMOD accepts any DAL-compatible encoder; its default is the
analytically fitted PCA autoencoder
[`daltoolboxdp::autoenc_pca_e()`](https://rdrr.io/pkg/daltoolboxdp/man/autoenc_pca_e.html).

## Usage

``` r
hmo_lemod(
  sw = 30L,
  r = 0.6,
  t = 0.3,
  autoencoder = NULL,
  autoencoder_args = list(),
  latent_adapter = identity,
  alphabet_candidates = 40:5,
  collision_floor = 0.1,
  qtd = 2L,
  false_motif_budget = 10,
  exclusion_radius = NULL,
  nms_radius = NULL,
  seed = 42L
)
```

## Arguments

- sw:

  Integer. Input sliding-window length.

- r:

  Numeric in `(0,1)`. Compression ratio; the latent width is
  `round(sw * (1-r))`.

- t:

  Numeric in `(0,1]`. Initial temporal fraction used for training.

- autoencoder:

  Optional function. DAL-compatible encoder constructor. When `NULL`
  (default), uses
  [`daltoolboxdp::autoenc_pca_e`](https://rdrr.io/pkg/daltoolboxdp/man/autoenc_pca_e.html).

- autoencoder_args:

  Named list passed to `autoencoder`. Use it, for example, to set
  `device = "cuda"` or iterative-training options.

- latent_adapter:

  Function applied to the encoder output. It must return a finite matrix
  with the configured latent width.

- alphabet_candidates:

  Integer vector evaluated from largest to smallest.

- collision_floor:

  Numeric in `[0,1)`. Minimum exact-word collision rate.

- qtd:

  Integer. Minimum recurrence support before calibration.

- false_motif_budget:

  Non-negative numeric occupancy budget.

- exclusion_radius, nms_radius:

  Non-negative temporal radii. `NULL` defaults to `sw`.

- seed:

  Integer seed forwarded to compatible iterative encoders.

## Value

An `hmo_lemod` object.
[`detect()`](https://cefet-rj-dal.github.io/harbinger/reference/detect.md)
returns the common Harbinger table and attaches model-selection details
as the `lemod_diagnostics` attribute.

## Details

LEMOD is one method with a configurable representation, not a collection
of separate detector classes. The default PCA encoder is a frozen tied
linear autoencoder executed by PyTorch after closed-form fitting.
Iterative dense, convolutional, recurrent, variational, or user-defined
encoders can be supplied through `autoencoder` and `autoencoder_args`
without changing motif selection. Normalization, encoder fitting, and
empirical quantile breakpoints use only the initial temporal training
prefix.

Resolution is selected as the largest candidate alphabet whose
exact-word collision rate reaches `collision_floor`. Recurrence support
is the smallest value whose expected number of false motifs under a
Poisson occupancy model is at most `false_motif_budget`.

## References

- Baldi P, Hornik K (1989). Neural networks and principal component
  analysis: Learning from examples without local minima. Neural Networks
  2(1), 53-58. doi:10.1016/0893-6080(89)90014-2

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
if (FALSE) { # \dontrun{
data(examples_motifs)
serie <- examples_motifs$synthetic_motif$serie

# Recommended configuration: PCA-initialized frozen linear autoencoder
model <- fit(hmo_lemod(sw = 30, r = 0.6), serie)
detection <- detect(model, serie)
attr(detection, "lemod_diagnostics")$selected_alphabet

# The same LEMOD method with another compatible encoder
dense <- hmo_lemod(autoencoder = daltoolboxdp::autoenc_e,
                   autoencoder_args = list(epochs = 5))
} # }
```
