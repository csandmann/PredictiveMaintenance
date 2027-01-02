# Open points

What is still missing in this proof of concept. Remove a point when it is done.

## On hold

- **Trained model** ([ADR-0009](decisions/0009-bake-model-from-git-into-container.md)): training, feature extraction, anomaly detector and Git LFS are missing. Until then, the classifier reports `"anomaly": null`.
- **Dashboard** ([ADR-0013](decisions/0013-dashboard-for-failure-notification.md)): it is missing. Until then, results and errors are only visible in the log.

## Security

- **Automatic checks in the workflow**: scan our code, the dependencies, the image and the Bicep files.
- **SBOM**: create a list of all software components in the image, to find out quickly whether a new vulnerability affects us.
- **Automatic updates**: the GitHub actions and dependencies are pinned, but nothing updates them (e.g. Dependabot).
- **Protection of `main`**: every push to `main` is deployed directly. Require a pull request with green tests.
- **Security overview**: describe the threats and the measures against them.

## Operation

- **Several device models**: there is only one classifier, for `metro-compressor`. Another device model needs its own classifier and its own scheduled job.
- **Detect silent devices**: if a device stops sending, the classifier only logs `"measurements": 0` and nobody is warned.
- **End of the Azure trial**: Azure switches off all resources after 30 days. Take screenshots of the running system before.

## Left out on purpose

- Monitoring of model drift and retraining ([ADR-0008](decisions/0008-azure-container-apps-runtime-environment.md))
- Requirements management ([ADR-0011](decisions/0011-no-requirements-management.md))
- Scaling of the backend ([ADR-0012](decisions/0012-build-only-public-interface-for-scale.md))
- Warnings by email ([ADR-0013](decisions/0013-dashboard-for-failure-notification.md))
