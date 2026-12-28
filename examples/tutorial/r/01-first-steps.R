source(url("https://raw.githubusercontent.com/cefet-rj-dal/harbinger/master/examples/seed.R"))
# Install Harbinger (if needed)
# install.packages("harbinger")

library(harbinger)

data(examples_anomalies)
dataset <- examples_anomalies$point_anomaly
head(dataset)

har_plot(harbinger(), dataset$serie, event = dataset$event)

model <- harbinger()

detection <- detect(model, dataset$serie)
head(detection)

har_plot(model, dataset$serie, detection, dataset$event)
