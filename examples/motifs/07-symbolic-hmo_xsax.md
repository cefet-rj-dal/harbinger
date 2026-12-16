## Objective

XSAX is an adaptive symbolic motif-discovery method whose canonical workflow selects alphabet resolution and recurrence support from the observed word vocabulary. The current `hmo_xsax(a, w, qtd)` interface exposes a fixed operating point for controlled use and backward compatibility. In this tutorial we:

- Load and visualize a motif dataset
- Configure `hmo_xsax(a, w, qtd)` and run detection
- Inspect and evaluate motif occurrences

## Method at a glance

XSAX uses empirical discretization and extensible fixed-width base-36 codes. Motifs are exactly recurrent symbolic words. This tutorial fixes `a` and `qtd`; the adaptive workflow treats both as properties inferred from the symbolic vocabulary.

## What you will do

- understand the purpose of the example and when the technique is useful
- follow the workflow from data loading to model fitting and detection
- inspect the evaluation outputs and the diagnostic plots produced by Harbinger








### Prepare the Example

This setup anchors the notebook in the series used to examine a configured XSAX operating point. Inspecting the raw signal first makes the recurrent structure visible before symbolic encoding.


``` r
source(url("https://raw.githubusercontent.com/cefet-rj-dal/harbinger/master/examples/seed.R"))
# Install Harbinger (if needed)
#install.packages("harbinger")
```






``` r
# Load required packages
library(daltoolbox)
library(harbinger) 
```






``` r
# Load example motif datasets
data(examples_motifs)
```




``` r
# Select the simple motif dataset
dataset <- examples_motifs$simple
head(dataset)
```

```
##       serie event
## 1 1.0000000 FALSE
## 2 0.9939124 FALSE
## 3 0.9275826 FALSE
## 4 0.8066889 FALSE
## 5 0.6403023 FALSE
## 6 0.4403224 FALSE
```







### Interpret the Result Visually

This first visual pass shows whether recurrent structure is clean, weak, local, or mixed with other effects before XSAX constructs symbolic words.


``` r
# Plot the raw time series
har_plot(harbinger(), dataset$serie)
```

![plot of chunk unnamed-chunk-5](fig/07-symbolic-hmo_xsax/unnamed-chunk-5-1.png)







### Configure the Method

The choices below define one controlled XSAX operating point. Alphabet size sets symbolic resolution, word size sets temporal context, and `qtd` sets fixed recurrence support.


``` r
# Configure XSAX motif discovery (alphabet=37, word=3, min occurrences=3)
model <- hmo_xsax(37, 3, 3)
```




``` r
# Fit the detector (learns binning thresholds)
set_example_seed()
model <- fit(model, dataset$serie)
```







### Run the Core Analysis

This is the moment where the notebook tests its central assumption on actual data. After applying `hmo_xsax(a, w, qtd)`, the important question is whether the resulting motif candidates really correspond to the pattern implied by the method description above, rather than to arbitrary numerical variation.


``` r
# Run motif discovery
detection <- detect(model, dataset$serie)
```




``` r
# Show detected motif starts
print(detection |> dplyr::filter(event == TRUE))
```

```
##   idx event  type    seq seqlen
## 1  25  TRUE motif 0N0P0R      3
## 2  50  TRUE motif 0N0P0R      3
## 3  75  TRUE motif 0N0P0R      3
```







### Evaluate What Was Found

The evaluation asks whether the motif candidates produced by `hmo_xsax(a, w, qtd)` match the labeled structure on this dataset. Read the scores as evidence about the method's assumptions in practice, not as detached summary numbers.


``` r
# Evaluate detections against labels
evaluation <- evaluate(model, detection$event, dataset$event)
print(evaluation$confMatrix)
```

```
##           event      
## detection TRUE  FALSE
## TRUE      3     0    
## FALSE     0     98
```







### Interpret the Result Visually

This visual check puts the model output back on top of the original signal. What matters now is whether the highlighted motif candidates line up with the structure suggested by the method, which is the real semantic test of whether the example is teaching the right lesson.


``` r
# Plot motifs and ground truth
har_plot(model, dataset$serie, detection, dataset$event)
```

![plot of chunk unnamed-chunk-11](fig/07-symbolic-hmo_xsax/unnamed-chunk-11-1.png)

## References

- Ogasawara, E., Salles, R., Porto, F., Pacitti, E. Event Detection in Time Series. Springer, 2025. doi:10.1007/978-3-031-75941-3
