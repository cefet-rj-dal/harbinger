source(url("https://raw.githubusercontent.com/cefet-rj-dal/harbinger/master/examples/seed.R"))
# Install Harbinger (if needed)
#install.packages("harbinger")

# Load required packages
library(daltoolbox)
library(harbinger) 

# Load example motif datasets
data(examples_motifs)

# Select the simple motif dataset
dataset <- examples_motifs$synthetic_motif
head(dataset)

# Plot the raw time series
har_plot(harbinger(), dataset$serie)

# Configure canonical adaptive XSAX with word size 3
model <- hmo_xsax(w = 3)

# Fit the detector (learns binning thresholds)
set_example_seed()
model <- fit(model, dataset$serie)

# Run motif discovery
detection <- detect(model, dataset$serie)

# Inspect the selected operating point
attr(detection, "xsax_diagnostics")[c("selected_alphabet", "selected_qtd")]

# Show detected motif starts
print(detection |> dplyr::filter(event == TRUE))

# Evaluate detections against labels
evaluation <- evaluate(model, detection$event, dataset$event)
print(evaluation$confMatrix)

# Plot motifs and ground truth
har_plot(model, dataset$serie, detection, dataset$event)
