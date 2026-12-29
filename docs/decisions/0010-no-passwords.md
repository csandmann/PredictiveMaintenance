---
status: accepted
decision-makers: csandmann
date: 2026-12-29
depends-on: [0003-Github-actions-as-ci-cd-platform.md, 0006-IoT-hub-for-data-ingestion.md, 0008-azure-container-apps-runtime-environment.md]
---

# Identities and secrets

## Context and Problem Statement

How do services, devices and the CI/CD platform authenticate to Azure?

## Decision Drivers

* Must be secure in case of leaks
* Must not come with maintenance overhead (re-issuing passwords, setting up PKI etc.)

## Considered Options

1. Managed identity, OpenID Connect and device keys
2. Stored passwords in GitHub Secrets and Azure Key Vault

## Decision Outcome

Chosen option: "1. Managed identity, OpenID Connect and device keys", because it does not require us to store long-lived passwords. For GitHub Actions, trust is tied to our repository rather than to a password. The simulator is an exception: it uses a device key, which is stored locally and not in Git.

## Pros and Cons of the Options

### Managed identity, OpenID Connect and device keys

Within Azure, we use managed identities. GitHub Actions authenticates to Azure via OpenID Connect. Devices authenticate to the IoT Hub with device keys.

* Good, because trust does not depend on passwords which can leak
* Bad, because it is more difficult to set up

### Stored passwords in GitHub Secrets and Azure Key Vault

* Good, because it is simple to set up
* Bad, because passwords can leak

## More Information

Related decisions:

* [ADR-0003](0003-Github-actions-as-ci-cd-platform.md)
* [ADR-0006](0006-IoT-hub-for-data-ingestion.md)
* [ADR-0008](0008-azure-container-apps-runtime-environment.md)
