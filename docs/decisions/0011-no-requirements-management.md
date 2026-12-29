---
status: accepted
decision-makers: csandmann
date: 2026-12-28
---

# No integrated requirements management

## Context and Problem Statement

Do we record requirements individually and trace them to design, code and tests?

## Decision Drivers

- Must keep the complexity of the project low
- Must leave the available time for architecture, deployment and security
- Should only include processes that resemble what is used in practice

## Considered Options

1. No integrated requirements management
2. Lightweight requirements in the repository (Markdown files or GitHub issues)
3. Dedicated requirements management tool

## Decision Outcome

Chosen option: "1. No integrated requirements management", because it would add significant complexity, and a version that fits this project would not be close to real requirements management at a medical device manufacturer. However, we cannot trace requirements to tests.

## More Information

Review this decision if the software is to be used in a real product or in a regulated environment.
