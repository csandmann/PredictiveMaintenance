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

### Open points

[`docs/open-points.md`](docs/open-points.md) lists what is still missing and what is left out on purpose.

## Development

The project uses [uv](https://docs.astral.sh/uv/). The code is split into three packages:

| Package | Content |
| --- | --- |
| [`metro-compressor-classifier`](packages/metro-compressor-classifier) | Detects anomalies in the measurements of metro compressors, without any knowledge of Azure. Also contains the [development code](packages/metro-compressor-classifier/development), e.g. for training |
| [`classifier-job`](packages/classifier-job) | Runs the classifier in Azure, independent of the device model: selects the devices, reads their measurements and logs the results |
| [`simulator`](packages/simulator) | Replays the dataset as if it came from a real compressor |

Run the tests with:

```shell
uv run pytest
```

## Usage

The commands below need the [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) with the IoT extension:

```shell
az login
az extension add --name azure-iot
```

Get the name of the IoT Hub and use it in place of `<hub>`:

```shell
az iot hub list --resource-group rg-predictive-maintenance --query "[0].name" --output tsv
```

### Add a device

Register the device, for example `compressor-02`:

```shell
az iot hub device-identity create --hub-name <hub> --device-id compressor-02 --auth-type login --output none
```

Set its tags. They tell the classifier the device model and that predictive maintenance is enabled ([ADR-0015](docs/decisions/0015-iot-hub-tags-for-device-selection.md)). The same file fits every device of this model:

```shell
az iot hub device-twin update --hub-name <hub> --device-id compressor-02 --auth-type login --tags infra/devices/metro-compressor.tags.json --query tags
```

Print its connection string, which the simulator needs:

```shell
az iot hub device-identity connection-string show --hub-name <hub> --device-id compressor-02 --auth-type login --output tsv
```

The connection string contains the secret key of the device. Never commit it.

### Run the simulator

1. Download the [MetroPT-3 dataset](https://archive.ics.uci.edu/dataset/791/metropt+3+dataset) and unzip it.
2. Create a file `.env` in the root of the repository. Git ignores it.

   ```text
   DEVICE_CONNECTION_STRING=<connection string of the device>
   ```

3. Send ten measurements, one every ten seconds:

   ```shell
   uv run simulator "<path to the CSV file>"
   ```

`--start` selects the first time in the dataset, `--count` the number of messages and `--interval` the seconds between them. The free IoT Hub accepts 8,000 messages per day, shared by all devices.

To simulate a second device at the same time, open another terminal and set `DEVICE_CONNECTION_STRING` there as an environment variable. It takes precedence over `.env`.

### Query the log

The classifier runs every hour and looks at the last two hours. To start it right away, wait two minutes after the simulator and run:

```shell
az containerapp job start --name job-classifier --resource-group rg-predictive-maintenance
```

In the [Azure portal](https://portal.azure.com), open `log-predictive-maintenance`, then **Logs**, and switch to **KQL mode**. New entries can take a few minutes to appear.

Latest results of all devices:

```kusto
ContainerAppConsoleLogs
| extend entry = parse_json(Log)
| where entry.event == "result"
| project TimeGenerated, device = tostring(entry.deviceId), measurements = tolong(entry.measurements), anomaly = tostring(entry.anomaly), classifier = tostring(entry.classifier), classifierVersion = tostring(entry.classifierVersion), commit = tostring(entry.commit)
| order by TimeGenerated desc
```

Errors:

```kusto
ContainerAppConsoleLogs
| extend entry = parse_json(Log)
| where entry.event == "error"
| project TimeGenerated, type = tostring(entry.type), message = tostring(entry.message), classifier = tostring(entry.classifier), classifierVersion = tostring(entry.classifierVersion), commit = tostring(entry.commit)
| order by TimeGenerated desc
```

`classifier` is the package which evaluated the measurements, and `classifierVersion` is its version. Whenever a change affects the results, raise it with `uv version --package metro-compressor-classifier --bump minor`. `commit` is the Git commit of the image and identifies code, model and libraries exactly. An empty `anomaly` means that there is no verdict.
