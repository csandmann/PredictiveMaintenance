"""Device selector: asks the IoT Hub which devices to evaluate (ADR-0015)."""

import requests
from azure.core.credentials import TokenCredential

API_VERSION = "2021-04-12"
TOKEN_SCOPE = "https://iothubs.azure.net/.default"


def select_devices(hub_hostname: str, device_model: str, credential: TokenCredential) -> list[str]:
    """Return the ids of all devices of one model with predictive maintenance enabled."""
    query = (
        "SELECT deviceId FROM devices "
        f"WHERE tags.deviceModel = '{device_model}' AND tags.predictiveMaintenance = true"
    )
    headers = {"Authorization": f"Bearer {credential.get_token(TOKEN_SCOPE).token}"}
    device_ids: list[str] = []
    while True:
        response = requests.post(
            f"https://{hub_hostname}/devices/query",
            params={"api-version": API_VERSION},
            headers=headers,
            json={"query": query},
            timeout=30,
        )
        response.raise_for_status()
        device_ids += [device["deviceId"] for device in response.json()]
        # Long results come in several pages
        continuation = response.headers.get("x-ms-continuation")
        if not continuation:
            return device_ids
        headers["x-ms-continuation"] = continuation
