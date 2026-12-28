---
status: accepted
decision-makers: csandmann
date: 2026-12-28
depends-on: [0002-Azure-as-cloud-provider.md]
---

# Infrastructure as code

## Context and Problem Statement

How do we create Azure resources in a traceable and repeatable way?


## Decision Drivers

- The format must be usable with Azure
- The format must be simple
- The format must allow a repeatable setup 

## Considered Options

* Bicep
* Terraform
* Manually in the Azure portal

## Decision Outcome

Chosen option: "1. Bicep", because it is the native format for Azure and we do not need to integrate AWS or local ressoures.

## More Information

<!-- When should the decision be reviewed? Sources? -->

Related decisions:

* [ADR-0002](0002-Azure-as-cloud-provider.md)
