library(daltoolbox)
library(daltoolboxdp)
library(harbinger)
data(examples_motifs)
serie <- examples_motifs$synthetic_motif$serie

model <- hmo_lemod(sw = 30, r = 0.6)
model <- fit(model, serie)
detection <- detect(model, serie)
print(detection[detection$event, ])
print(attr(detection, "lemod_diagnostics")[c(
  "autoencoder", "selected_alphabet", "selected_qtd"
)])

dense <- hmo_lemod(
  sw = 30,
  r = 0.6,
  autoencoder = daltoolboxdp::autoenc_e,
  autoencoder_args = list(epochs = 5)
)
print(c(autoencoder = dense$autoencoder_name, latent_width = dense$w))
