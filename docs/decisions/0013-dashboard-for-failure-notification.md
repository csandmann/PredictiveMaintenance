---
status: accepted
decision-makers: csandmann
date: 2026-12-29
depends-on: [0002-Azure-as-cloud-provider.md, 0008-azure-container-apps-runtime-environment.md]
---

# Failure notification

## Context and Problem Statement

How does the service department learn about an upcoming failure?

## Decision Drivers

- Should not flood anyone with emails (especially during testing)
- Must be simple to implement

## Considered Options

1. Email
3. Dashboard

## Decision Outcome

Chosen option: "3. Dashboard", because this is a proof of concept and nobody should receive a lot of emails. The classifier only writes its result to the log, and the dashboard displays it. However, a warning is only noticed when somebody looks at the dashboard.

## Pros and Cons of the Options

### Email

* Good, because it would scale for a real-world application
* Bad, because it requires additional Azure resources

### Dashboard

* Good, because it can show the history of the measurements
* Good, because it is few overhead
* Bad, because it does not show a real-world application

## More Information

Related decisions:

* [ADR-0002](0002-Azure-as-cloud-provider.md)
* [ADR-0007](0007-time-based-classifier-trigger.md)
* [ADR-0008](0008-azure-container-apps-runtime-environment.md)
