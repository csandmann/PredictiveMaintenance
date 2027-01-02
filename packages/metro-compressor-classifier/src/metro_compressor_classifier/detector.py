"""Anomaly detector: decides whether the measurements of one device look unusual."""

from typing import Any


def detect_anomaly(measurements: list[dict[str, Any]]) -> bool | None:
    """Return whether the measurements contain an anomaly, or None if this is unknown.

    Each measurement has a `timestamp` and the values of all `sensors`. The list is
    ordered by time and can be empty.
    """
    # Stub: there is no trained model yet (ADR-0009)
    return None
