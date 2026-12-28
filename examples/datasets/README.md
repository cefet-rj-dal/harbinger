
# Dataset Examples

This folder introduces the collections distributed through the `united`
integration. Its purpose is practical: help the reader understand what
each benchmark contains before using it in anomaly, change-point, or
motif experiments.

Each flavor (such as `oil_3w_Type_1`..`oil_3w_Type_8`, each NAB
sub-corpus, Yahoo `A1`..`A4`, UCR domains, and MIT-BIH scales) is
packaged as its own distinct dataset.

## Task Taxonomy (29 UniTED Datasets)

| Task | Datasets |
|----|----|
| **Univariate Anomaly** | `A1Benchmark`, `A2Benchmark`, `A3Benchmark`, `A4Benchmark`, `nab_artificialWithAnomaly`, `nab_realAWSCloudwatch`, `nab_realAdExchange`, `nab_realKnownCause`, `nab_realTraffic`, `nab_realTweets`, `ucr_ecg`, `ucr_int_bleeding`, `ucr_nasa`, `ucr_power_demand`, `gecco`, `smd`, `psm` |
| **Multivariate Anomaly** | `gecco`, `smd`, `psm`, `oil_3w_Type_1`, `oil_3w_Type_2`, `oil_3w_Type_4`, `oil_3w_Type_5`, `oil_3w_Type_6`, `oil_3w_Type_7`, `oil_3w_Type_8` |
| **Change Point** | `tcpd`, `tssb`, `oil_3w_Type_1`, `oil_3w_Type_2`, `oil_3w_Type_4`, `oil_3w_Type_5`, `oil_3w_Type_6`, `oil_3w_Type_7`, `oil_3w_Type_8`, `A3Benchmark`, `A4Benchmark` |
| **Motifs** | `mit_bih_50k`, `mit_bih_350k`, `mit_bih_650k` |
| **Discords** | `ucr_ecg`, `ucr_int_bleeding`, `ucr_nasa`, `ucr_power_demand` |

## Benchmark Archives

- [01-benchmarks-yahoo_benchmarks.md](/examples/datasets/01-benchmarks-yahoo_benchmarks.md) -
  Yahoo Webscope S5 benchmark groups (`A1`–`A4`; `A3`/`A4` also include
  change points).
- [02-benchmarks-nab.md](/examples/datasets/02-benchmarks-nab.md) - 6
  distinct Numenta Anomaly Benchmark collections.
- [03-benchmarks-ucr.md](/examples/datasets/03-benchmarks-ucr.md) - 4
  UCR Anomaly Archive domain datasets for subsequence anomaly/discord
  studies.

## Domain Collections

- [04-domain-mit_bih.md](/examples/datasets/04-domain-mit_bih.md) - 3
  standardized motif-labeled MIT-BIH benchmark scales (`50k`, `350k`,
  `650k`).
- [05-domain-oil_3w.md](/examples/datasets/05-domain-oil_3w.md) - 7
  distinct 3W oil-well fault-type datasets with multivariate sensor
  readings and change points.
- [06-domain-gecco.md](/examples/datasets/06-domain-gecco.md) - GECCO
  water-quality multivariate series for real-world anomaly analysis.
