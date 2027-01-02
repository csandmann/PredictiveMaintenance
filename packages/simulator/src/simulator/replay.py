"""Reads MetroPT-3 rows and turns them into messages."""

import csv
import json
from collections.abc import Iterator
from datetime import UTC, datetime
from itertools import islice
from pathlib import Path

# The dataset contains one row every 10 seconds
ROW_INTERVAL_SECONDS = 10


def read_rows(csv_file: Path, start: datetime | None, count: int) -> Iterator[dict[str, str]]:
    """Yield `count` rows, beginning with the first one at or after `start`."""
    with csv_file.open(newline="", encoding="utf-8") as file:
        rows = csv.DictReader(file)
        if start is not None:
            rows = (row for row in rows if datetime.fromisoformat(row["timestamp"]) >= start)
        yield from islice(rows, count)


def create_message(row: dict[str, str], now: datetime) -> str:
    """Create the JSON message for one row.

    The measurement is sent as if it was taken now, because the classifier looks
    at the last hours. The time in the dataset is kept as `sourceTimestamp`.
    """
    sensors = {
        name: round(float(value), 4) for name, value in row.items() if name not in ("", "timestamp")
    }
    message = {
        "timestamp": now.astimezone(UTC).isoformat(timespec="seconds"),
        "sourceTimestamp": datetime.fromisoformat(row["timestamp"]).isoformat(),
        "sensors": sensors,
    }
    return json.dumps(message, separators=(",", ":"))
