## Objective

LEMOD separates motif discovery from representation learning. It encodes normalized sliding windows into a latent space through a configurable DAL encoder, then applies the adaptive symbolic backend shared with `hmo_xsax()`. This tutorial shows the single LEMOD API and its recommended PCA-autoencoder default.

## Method at a glance

The default `hmo_lemod()` uses `daltoolboxdp::autoenc_pca_e`: PCA is fitted analytically, its tied linear weights are loaded into frozen PyTorch layers, and no gradient epochs are required. Passing another compatible encoder changes only the representation, not the motif-selection rule.

### Prepare the example


``` r
library(daltoolbox)
library(daltoolboxdp)
library(harbinger)
data(examples_motifs)
serie <- examples_motifs$synthetic_motif$serie
```

### Fit the recommended configuration


``` r
model <- hmo_lemod(sw = 30, r = 0.6)
model <- fit(model, serie)
detection <- detect(model, serie)
print(detection[detection$event, ])
```

```
##    idx event  type          seq seqlen  entropy
## 42  42  TRUE motif 034400444044     30 1.280672
```

``` r
print(attr(detection, "lemod_diagnostics")[c(
  "autoencoder", "selected_alphabet", "selected_qtd"
)])
```

```
## $autoencoder
## [1] "daltoolboxdp::autoenc_pca_e"
## 
## $selected_alphabet
## [1] 5
## 
## $selected_qtd
## [1] 2
```

### Change only the representation


``` r
dense <- hmo_lemod(
  sw = 30,
  r = 0.6,
  autoencoder = daltoolboxdp::autoenc_e,
  autoencoder_args = list(epochs = 5)
)
print(c(autoencoder = dense$autoencoder_name, latent_width = dense$w))
```

```
##               autoencoder              latent_width 
## "daltoolboxdp::autoenc_e"                      "12"
```

`dense` is still LEMOD. "LEMOD-PCA" is a description of the default configuration, not a second detector class.

## References

- Bourlard, H., & Kamp, Y. (1988). Auto-association by multilayer perceptrons and singular value decomposition. Biological Cybernetics, 59(4-5), 291-294. doi:10.1007/BF00332918
- Baldi, P., & Hornik, K. (1989). Neural networks and principal component analysis: Learning from examples without local minima. Neural Networks, 2(1), 53-58. doi:10.1016/0893-6080(89)90014-2
- Lin, J., Keogh, E., Lonardi, S., & Chiu, B. (2007). Experiencing SAX: a novel symbolic representation of time series. Data Mining and Knowledge Discovery, 15(2), 107-144. doi:10.1007/s10618-007-0064-z
- Chao, A. (1984). Nonparametric estimation of the number of classes in a population. Scandinavian Journal of Statistics, 11(4), 265-270.
- Ogasawara, E., Salles, R., Porto, F., & Pacitti, E. (2025). Event Detection in Time Series. Springer. doi:10.1007/978-3-031-75941-3
