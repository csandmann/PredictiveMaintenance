---
status: accepted
decision-makers: csandmann
date: 2027-01-02
depends-on: [0003-Github-actions-as-ci-cd-platform.md, 0005-single-code-repository-with-uv.md, 0008-azure-container-apps-runtime-environment.md]
---

# Model versioning and delivery

## Context and Problem Statement

Where is the trained model stored, and how does it get into operation?

## Decision Drivers

- The pipeline (preprocessing, feature extraction, postprocessing) must be kept alongside the model
- The trained model should be easy to verify

## Considered Options

1. Git LFS, baked into the container at build time
2. Blob Storage, baked into the container at build time
3. Blob Storage, loaded by the container at startup
4. Azure Machine Learning model registry

## Decision Outcome

Chosen option: "1. Git LFS, baked into the container at build time", because every commit then contains the code and the model which belong together. GitHub Actions gets the model with the code, so no separate model storage is needed. It also allows to replicate the container on a local machine.

## Pros and Cons of the Options

### Git LFS, baked into the container at build time

Git only stores a small reference, the model file itself is stored in the LFS storage of GitHub.

* Good, because code and model always have the same version
* Good, because it requires no additional resource
* Good, because it allows to run the distributed model locally
* Bad, because storage and downloads are limited in the free plan (10 GiB of storage, 10 GiB of downloads per month)

### Blob Storage, baked into the container at build time

* Good, because it allows to run the distributed model locally
* Good, because it can handle many large models
* Bad, because the version of the model needs to be tracked separately in Git

### Blob Storage, loaded by the container at startup

* Good, because it allows to run the distributed model locally
* Bad, because it separates code and model, which might introduce errors

### Azure Machine Learning model registry

* Bad, because it makes it more difficult to use a model
* Bad, because it separates code and model

## More Information

- <https://docs.github.com/en/billing/concepts/product-billing/git-lfs>

Related decisions:

* [ADR-0003](0003-Github-actions-as-ci-cd-platform.md)
* [ADR-0005](0005-single-code-repository-with-uv.md)
* [ADR-0008](0008-azure-container-apps-runtime-environment.md)
