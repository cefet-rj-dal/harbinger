source(url("https://raw.githubusercontent.com/cefet-rj-dal/harbinger/master/examples/seed.R"))
# Install Harbinger (if needed)
#install.packages("harbinger")

# Load required packages
library(daltoolbox)
library(harbinger) 

# Load example anomaly datasets
data(examples_anomalies)

# Select a simple anomaly dataset
dataset <- examples_anomalies$point_anomaly
head(dataset)

# Plot the raw time series
har_plot(harbinger(), dataset$serie)

# Configure ARIMA-based anomaly detector
model <- hanr_arima()

# Fit the detector (estimates ARIMA order and caches parameters)
set_example_seed()
model <- fit(model, dataset$serie)

# Run detection to compute residual magnitudes and flags
detection <- detect(model, dataset$serie)

# Show detected anomaly indices
print(detection |> dplyr::filter(event == TRUE))

# Evaluate detections against labeled events
evaluation <- evaluate(model, detection$event, dataset$event)
print(evaluation$confMatrix)

# Plot detections vs. ground truth
har_plot(model, dataset$serie, detection, dataset$event)

# Plot the residual magnitude and the decision thresholds
har_plot(model, attr(detection, "res"), detection, dataset$event, yline = attr(detection, "threshold"))
