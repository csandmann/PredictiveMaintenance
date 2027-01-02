"""Measurement reader: loads recent measurements from the storage (ADR-0014)."""

import json
from collections import defaultdict
from datetime import datetime
from typing import Any

from azure.storage.blob import ContainerClient


def read_measurements(
    container: ContainerClient, since: datetime
) -> dict[str, list[dict[str, Any]]]:
    """Return the measurements taken since `since`, per device id and ordered by time."""
    measurements = defaultdict(list)
    for blob in container.list_blobs():
        if blob.last_modified < since:
            continue
        content = container.download_blob(blob.name, encoding="utf-8").readall()
        # The IoT Hub writes one message per line
        for line in content.splitlines():
            if not line.strip():
                continue
            message = json.loads(line)
            measurement = message["Body"]
            if datetime.fromisoformat(measurement["timestamp"]) >= since:
                # The IoT Hub sets this id itself, so a device cannot pretend to be another one
                device_id = message["SystemProperties"]["connectionDeviceId"]
                measurements[device_id].append(measurement)
    for device_measurements in measurements.values():
        device_measurements.sort(key=lambda m: datetime.fromisoformat(m["timestamp"]))
    return dict(measurements)
