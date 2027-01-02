---
status: accepted
decision-makers: csandmann
date: 2026-12-28
---

# Classifier trigger

## Context and Problem Statement

When does the classifier evaluate new data?

## Decision Drivers

- Must minimize the workload
- Must be fast enough to warn before a failure

## Considered Options

1. On every message
2. On a fixed schedule

## Decision Outcome

Chosen option: "2. On a fixed schedule", because running the classifier every X hours minimizes the workload, and wear develops slowly enough that an immediate evaluation is not needed. However, a warning can be delayed by up to X hours.

X is defined in [ADR-0017](0017-run-classifier-every-hour.md).

## More Information

Related decisions:

* [ADR-0008](0008-azure-container-apps-runtime-environment.md)
* [ADR-0017](0017-run-classifier-every-hour.md)
