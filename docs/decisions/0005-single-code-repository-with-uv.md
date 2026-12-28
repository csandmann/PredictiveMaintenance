---
status: accepted
decision-makers: csandmann
date: 2026-12-28
---

# Repository structure

## Context and Problem Statement

How do we split feature extraction, training, classifier, simulator and infrastructure across repositories?

## Decision Drivers

- Must not use more than one repository
- Must provide modular components
- Must allow to make simple releases
- Must pin dependencies and python version

## Considered Options

1. One repository with uv workspaces
2. One repository with a single Python package
3. Multiple repositories

## Decision Outcome

Chosen option: "1. One repository with uv workspaces", because it allows a modular setup, easy dependency management and everything comes within one repo.