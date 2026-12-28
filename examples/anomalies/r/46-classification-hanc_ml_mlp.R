source(url("https://raw.githubusercontent.com/cefet-rj-dal/harbinger/master/examples/seed.R"))
# Install Harbinger (only once, if needed)
#install.packages("harbinger")

# Load required packages
library(daltoolbox)
library(harbinger) 

# Load example datasets bundled with harbinger
data(examples_anomalies)

# Use the "tt" time series (labeled)
dataset <- examples_anomalies$train_test

head(dataset)

# Plot the time series
har_plot(harbinger(), dataset$serie)

# Data preprocessing: split and scale


train <- dataset[1:80,]
test <- dataset[-(1:80),]

norm <- minmax()
set_example_seed()
norm <- fit(norm, train)
train_n <- transform(norm, train)
summary(train_n)

# Define MLP classifier for events (hanc_ml + cla_mlp)
model <- hanc_ml(cla_mlp("event", c("FALSE", "TRUE"), size=3, decay=0.03))

# Fit the model on training data
set_example_seed()
model <- fit(model, train_n)
detection <- detect(model, train_n)
print(detection |> dplyr::filter(event==TRUE))
# Evaluate training performance
evaluation <- evaluate(model, detection$event, as.logical(train_n$event))
print(evaluation$confMatrix)

# Plot training detections
  har_plot(model, train_n$serie, detection, as.logical(train_n$event))

# Prepare test data (apply same scaler)
  test_n <- transform(norm, test)

# Detect and evaluate on test data
  detection <- detect(model, test_n)

  print(detection |> dplyr::filter(event==TRUE))

  evaluation <- evaluate(model, detection$event, as.logical(test_n$event))
  print(evaluation$confMatrix)

# Plot test detections
  har_plot(model, test_n$serie, detection, as.logical(test_n$event))

# Plot residual scores and threshold
har_plot(model, attr(detection, "res"), detection, test_n$event, yline = attr(detection, "threshold"))
