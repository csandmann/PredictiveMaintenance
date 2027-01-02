---
status: accepted
decision-makers: csandmann
date: 2027-01-02
depends-on: [0003-Github-actions-as-ci-cd-platform.md, 0008-azure-container-apps-runtime-environment.md, 0010-no-passwords.md]
---

# Image registry

## Context and Problem Statement

Where do we store the container images which GitHub Actions builds and Azure Container Apps runs?

## Decision Drivers

- Must work without stored passwords
- Must also work with private images, because a real product would not publish its model
- Must be simple to set up

## Considered Options

1. Azure Container Registry
2. GitHub Container Registry

## Decision Outcome

Chosen option: "1. Azure Container Registry", because Azure Container Apps can pull private images from it with a managed identity. GitHub Actions pushes the images via OpenID Connect, so no password needs to be stored. However, the registry is an additional paid resource.

## Pros and Cons of the Options

### Azure Container Registry

* Good, because it works with managed identities
* Good, because it can be created with Bicep like all other resources
* Bad, because it costs money even when it is not used

### GitHub Container Registry

* Good, because it requires no additional Azure resource
* Good, because GitHub Actions can push to it without further setup
* Bad, because Azure needs a stored access token to pull private images

## More Information

- <https://learn.microsoft.com/en-us/azure/container-apps/managed-identity-image-pull>
- <https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-container-registry>

Related decisions:

* [ADR-0003](0003-Github-actions-as-ci-cd-platform.md)
* [ADR-0008](0008-azure-container-apps-runtime-environment.md)
* [ADR-0009](0009-bake-model-from-git-into-container.md)
* [ADR-0010](0010-no-passwords.md)
