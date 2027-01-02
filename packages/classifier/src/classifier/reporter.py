"""Result reporter: writes one JSON line per result to the log (ADR-0013)."""

import json
import os
from typing import Any


def report(event: str, **values: Any) -> None:
    """Write to standard output, which Azure forwards to the log."""
    # The Git commit of the image, so that every result can be traced to code and model
    version = os.environ.get("CLASSIFIER_VERSION", "local")
    print(json.dumps({"event": event, "version": version} | values), flush=True)
