import json
from datetime import UTC, datetime
from pathlib import Path

import pytest

from simulator.replay import create_message, read_rows

HEADER = ",timestamp,TP2,Motor_current,COMP\n"


@pytest.fixture
def csv_file(tmp_path: Path) -> Path:
    path = tmp_path / "data.csv"
    path.write_text(
        HEADER
        + "0,2020-02-01 00:00:00,-0.012,0.04,1.0\n"
        + "10,2020-02-01 00:00:10,-0.014,0.05,1.0\n"
        + "20,2020-02-01 00:00:19,-0.016,0.06,0.0\n",
        encoding="utf-8",
    )
    return path


def test_read_rows_stops_after_count(csv_file):
    assert len(list(read_rows(csv_file, start=None, count=2))) == 2


def test_read_rows_begins_at_start(csv_file):
    rows = list(read_rows(csv_file, start=datetime(2020, 2, 1, 0, 0, 5), count=10))
    assert [row["timestamp"] for row in rows] == ["2020-02-01 00:00:10", "2020-02-01 00:00:19"]


def test_message_contains_sensors_and_both_times(csv_file):
    row = next(read_rows(csv_file, start=None, count=1))
    message = json.loads(create_message(row, datetime(2027, 1, 2, 9, 0, tzinfo=UTC)))
    assert message == {
        "timestamp": "2027-01-02T09:00:00+00:00",
        "sourceTimestamp": "2020-02-01T00:00:00",
        "sensors": {"TP2": -0.012, "Motor_current": 0.04, "COMP": 1.0},
    }


def test_message_with_all_sensors_counts_as_one_in_the_free_tier():
    """The free tier of the IoT Hub counts every started 0.5 KB as a message."""
    names = (
        "TP2 TP3 H1 DV_pressure Reservoirs Oil_temperature Motor_current COMP DV_eletric "
        "Towers MPG LPS Pressure_switch Oil_level Caudal_impulses"
    ).split()
    row = {"": "0", "timestamp": "2020-02-01 00:00:00"} | dict.fromkeys(names, "53.61234567890123")
    assert len(create_message(row, datetime.now(UTC))) <= 512
