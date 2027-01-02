"""Result reporter: writes one JSON line per result to the log (ADR-0013)."""

import json
from typing import Any


def report(event: str, **values: Any) -> None:
    """Write to standard output, which Azure forwards to the log."""
    print(json.dumps({"event": event} | values), flush=True)
