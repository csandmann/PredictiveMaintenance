---
status: accepted
decision-makers: csandmann
date: 2027-01-02
depends-on: [0007-time-based-classifier-trigger.md]
---

# Repeat interval of the classifier

## Context and Problem Statement

How often does the classifier run?

## Decision Drivers

- Must be simple to define
- Must be easy to change later

## Considered Options

1. Arbitrary fixed value (1 hour)
2. Value derived from real requirements (e.g. speed of wear, reaction time of the service department)

## Decision Outcome

Chosen option: "1. Arbitrary fixed value (1 hour)", because this is a proof of concept and there are no real requirements from which a value could be derived.

**The value of 1 hour is entirely arbitrary.** It is not based on an analysis of the data or on any requirement, and must not be used as a reference for a real product. It is only a setting of the scheduled job and can be changed at any time.

## More Information

Related decisions:

* [ADR-0007](0007-time-based-classifier-trigger.md)
* [ADR-0008](0008-azure-container-apps-runtime-environment.md)
