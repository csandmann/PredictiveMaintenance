---
status: accepted
decision-makers: csandmann
date: 2026-12-28
depends-on: [0002-Azure-as-cloud-provider.md, 0007-time-based-classifier-trigger.md]
---

# Classifier runtime environment

## Context and Problem Statement

Which Azure service runs the container with the classifier?

## Decision Drivers

- Workflow must be close to development environment
- Not much overhead in setup / maintenance
- Workflow should support model-drift monitoring.

## Considered Options

1. Azure Container Apps (scheduled job)
2. Azure Functions
3. Azure Kubernetes Service
4. Azure Machine Learning endpoint

## Decision Outcome

Chosen option: "1. Azure Container Apps (scheduled job)", because it allows to mirror the development pipeline directly. Deployment as an azure function seems to be more complicated. However, model-drift needs to be implemented separately.

## Pros and Cons of the Options

### Azure Container Apps (scheduled job)

Spins up a container every X hours and runs a designated python function.

* Good, because the same workflow works on a local machine
* Good, because everything is encapsulated in the docker image

### Azure Functions

Calls a python function every X hours.

* Good, because a similar workflow works on a local machine
* Bad, because the way to deliver such a function seems complicated
* Bad, because it requires to add azure-dependent python code
* Bad, because it means that azure's python version needs to be used

### Azure Kubernetes Service

- Bad, because it is overkill for this project

### Azure Machine Learning endpoint

- Good, because it allows to monitor model-drift
- Good, because it is tailored for exactly this kind of scenario
- Bad, because it requires a lot of configuration in azure (pipelines, models, etc)
- Bad, because it is not easy to replicate the same behavior on a developer's machine

## More Information

Related decisions:

* [ADR-0002](0002-Azure-as-cloud-provider.md)
* [ADR-0007](0007-time-based-classifier-trigger.md)
