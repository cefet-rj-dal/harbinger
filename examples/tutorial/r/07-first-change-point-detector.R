source(url("https://raw.githubusercontent.com/cefet-rj-dal/harbinger/master/examples/seed.R"))
library(harbinger)

data(examples_changepoints)
dataset <- examples_changepoints$mean_shift
head(dataset)

har_plot(harbinger(), dataset$serie, event = dataset$event)

model <- hcp_amoc()
detection <- detect(model, dataset$serie)
detection

har_plot(model, dataset$serie, detection, dataset$event)
