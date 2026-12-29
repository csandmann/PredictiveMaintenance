---
status: accepted
decision-makers: csandmann
date: 2026-12-28
---

# CI/CD platform

## Context and Problem Statement

Which platform automatically checks and delivers changes?

## Decision Drivers

- The platform must be easy to set up
- The platform should not add much overhead
- The platform should allow to easily integrate SAST/SBOMs/DAST/SCA/code reviews etc.
- The platform must allow to push docker images to the cloud

## Considered Options

* GitHub Actions
* Jenkins

## Decision Outcome

Chosen option: "GitHub Actions", because it is easy to set up, allows to push docker images to the cloud and does not require setting up, running and maintaining a separate server.
