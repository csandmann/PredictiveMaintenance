---
status: accepted
decision-makers: csandmann
date: 2026-12-29
---

# Build only the public interface for scale

## Context and Problem Statement

For which number of devices and which data volume do we design the pipeline?

## Decision Drivers

- Must keep the implementation simple in the beginning
- Must allow the backend to become more complex later

## Considered Options

1. Do not build for scale (one device, data fits in memory)
2. Build for a fleet from the start (e.g. distributed processing with Apache Spark)
3. Build only the publicly facing interface for scale, but keep it simple in the backend

## Decision Outcome

Chosen option: "3. Build only the publicly facing interface for scale, but keep it simple in the backend", because it allows us to keep everything simple in the beginning but make it more complex later.

## More Information

Related decisions:

* [ADR-0006](0006-IoT-hub-for-data-ingestion.md)
* [ADR-0008](0008-azure-container-apps-runtime-environment.md)
* [ADR-0009](0009-deliver-models-in-container-to-blob-storage.md)
