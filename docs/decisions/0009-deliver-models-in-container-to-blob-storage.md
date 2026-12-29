---
status: accepted
decision-makers: csandmann
date: 2026-12-29
depends-on: [0008-azure-container-apps-runtime-environment.md]
---

# Model versioning and delivery

## Context and Problem Statement

Where is the trained model stored, and how does it get into operation?

## Decision Drivers

- The pipeline (preprocessing, feature extraction, postprocessing) must be kept alongside the model
- The trained model should be easy to verify

## Considered Options

1. Blob Storage, baked into the container at build time
2. Blob Storage, loaded by the container at startup
3. Azure Machine Learning model registry

## Decision Outcome

Chosen option: "1. Blob Storage, baked into the container at build time", because it is simple, allows to replicate the container on a local machine and keeps code and model together.

## Pros and Cons of the Options

### Blob Storage, baked into the container at build time

* Good, because it keeps code and model together
* Good, because it allows to run the distributed model locally
* Good, because it integrates nicely with [0008-azure-container-apps-runtime-environment](0008-azure-container-apps-runtime-environment.md)

### Blob Storage, loaded by the container at startup

* Good, because it allows to run the distributed model locally
* Bad, because it separates code and model, which might introduce errors

### Azure Machine Learning model registry

* Bad, because it makes it more difficult to use a model
* Bad, because it separates code and model

## More Information

Related decisions:

* [ADR-0008](0008-azure-container-apps-runtime-environment.md)
