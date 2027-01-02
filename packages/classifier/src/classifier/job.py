"""Entry point: evaluates every selected device once and stops."""

import os
import sys
from datetime import UTC, datetime, timedelta

from azure.identity import DefaultAzureCredential
from azure.storage.blob import ContainerClient

from classifier.reader import read_measurements
from classifier.reporter import report
from classifier.selector import select_devices


def main() -> None:
    try:
        run()
    except Exception as error:
        report("error", type=type(error).__name__, message=str(error))
        sys.exit(1)


def run() -> None:
    # In Azure this is the managed identity, on a developer PC the login of the Azure CLI
    credential = DefaultAzureCredential()
    device_ids = select_devices(
        os.environ["IOT_HUB_HOSTNAME"], os.environ["DEVICE_MODEL"], credential
    )

    since = datetime.now(UTC) - timedelta(hours=float(os.environ["LOOKBACK_HOURS"]))
    container = ContainerClient(
        os.environ["STORAGE_URL"], container_name="measurements", credential=credential
    )
    measurements = read_measurements(container, since)

    for device_id in device_ids:
        device_measurements = measurements.get(device_id, [])
        # Placeholder: features and anomaly detection follow with the trained model
        report(
            "result",
            deviceId=device_id,
            measurements=len(device_measurements),
            lastMeasurement=device_measurements[-1]["timestamp"] if device_measurements else None,
            anomaly=None,
        )
    report("finished", devices=len(device_ids))
