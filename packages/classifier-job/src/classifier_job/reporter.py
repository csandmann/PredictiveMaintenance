"""Result reporter: writes one JSON line per result to the log (ADR-0013)."""

import json
import os
from importlib.metadata import version
from typing import Any


def report(event: str, **values: Any) -> None:
    """Write to standard output, which Azure forwards to the log."""
    versions = {
        # Raised by hand when the results of the classifier change
        "classifierVersion": version("classifier"),
        # Identifies code, model and libraries of the image exactly
        "commit": os.environ.get("GIT_COMMIT", "local"),
    }
    print(json.dumps({"event": event} | versions | values), flush=True)
