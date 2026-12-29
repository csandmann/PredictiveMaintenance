---
status: accepted
decision-makers: csandmann
date: 2026-12-28
---

# Cloud provider

## Context and Problem Statement

On which platform do we run the pipeline?

## Decision Drivers

- The cloud provider must have a free plan
- The cloud provider must be suitable for a large-scale predictive maintenance pipeline
- The cloud provider should be used at *company*
- The cloud provider must provide simple configuration interfaces

## Considered Options

1. Microsoft Azure
2. Amazon Web Services
3. Google Cloud
4. Self-hosted server

## Decision Outcome

Chosen option: "1. Microsoft Azure", because it is mentioned on *COMPANY*'s website and provides an endpoint to collect IoT data.

## Pros and Cons of the Options

### Microsoft Azure

* Good, because it is mentioned on company's career/software engineering website
* Good, because it provides a free-tier account
* Good, because it provides the *IoT Hub* to integrate IoT devices

### Amazon Web Services

* Good, because it provides a free-tier account
* Good, because it provides the *IoT Core* to integrate IoT devices
* Bad, because it is not mentioned on company's career/software engineering website

### Google Cloud

* Good, because it provides a free-tier account
* Bad, because it does not provide a component to integrate IoT devices
* Bad, because it is not mentioned on company's career/software engineering website

### Self-hosted server

* Good, because it offers maximum flexibility
* Bad, because it does not provide a component to integrate IoT devices
* Bad, because it is not mentioned on company's career/software engineering website
* Bad, because scaling is difficult and would likely not be used for large-scale rollout
