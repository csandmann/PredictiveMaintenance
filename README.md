# Predictive Maintenance

A proof of concept for predictive maintenance on Microsoft Azure. A simulated compressor sends measurements to the cloud. A classifier regularly checks them for anomalies, and a dashboard shows warnings before a failure.

The focus is on the architecture and the deployment, not on the quality of the classifier. The architecture is documented, the implementation is in progress.

## Documentation

The documentation is kept next to the code in [`docs/`](docs).

### Architecture

[`docs/architecture/`](docs/architecture) describes the system with the [C4 model](https://c4model.com/), from the outside to the inside:

| Diagram | Question it answers |
| --- | --- |
| [Context](docs/architecture/c4-context.png) | Who uses the system, and what does it exchange with the outside? |
| [Container](docs/architecture/c4-container.png) | Which services does it consist of, and how does the data flow? |
| [Component](docs/architecture/c4-component-classifier.png) | How is the classifier structured? |
| [Deployment](docs/architecture/c4-deployment.png) | Where does everything run, and how does a new version get there? |

The diagrams are written in [PlantUML](https://plantuml.com/). Edit the `.puml` file and render the `.png` next to it again.

![Container diagram](docs/architecture/c4-container.png)

### Decisions

[`docs/decisions/`](docs/decisions/README.md) explains why the system is built this way. Each file records one decision with its alternatives, in the [MADR](https://adr.github.io/madr/) format.

## Development

The project uses [uv](https://docs.astral.sh/uv/). Run the tests with:

```shell
uv run pytest
```
