---
status: accepted
decision-makers: csandmann
date: 2026-12-28
---

# Dataset and Model Objective

## Context and Problem Statement

Which dataset do we use to develop and demonstrate the pipeline, and what should the model predict?

## Decision Drivers

- The dataset must be easy to integrate
- The dataset must be publicly available
- The dataset should be related to *COMPANY*'s products

## Considered Options

1. MetroPT-3 (anomaly detection for a compressor's air production unit)
2. NASA C-MAPSS (remaining useful life of a turbine)
3. Custom simulation

## Decision Outcome

Chosen option: "1. MetroPT-3", because it is publicly available, has some similarities to existing products and is easy to integrate (.csv).

## Pros and Cons of the Options

### MetroPT-3 (anomaly detection)

* Good, because it is publicly available
* Good, because it is a small .csv dataset
* Good, because it has some connection to *COMPANY*'s devices
* Bad, because it only has four failure cases.

### NASA C-MAPSS (remaining useful life)

* Good, because it is publicly available
* Good, because it seems to be widely used in predictive maintenance
* Bad, because it is much bigger and significantly more complex than MetroPT-3
* Bad, because it has no connection to *COMPANY*'s devices

### Custom simulation

* Good, because it allows for maximal flexibility 
* Bad, because it comes with significantly more overhead
* Bad, because many more assumptions need to be made
