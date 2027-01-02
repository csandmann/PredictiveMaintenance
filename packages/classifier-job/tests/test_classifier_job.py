import json
from datetime import UTC, datetime
from importlib.metadata import version
from types import SimpleNamespace
from unittest.mock import MagicMock, patch

import pytest

from classifier_job import job
from classifier_job.reader import read_measurements
from classifier_job.reporter import report
from classifier_job.selector import select_devices

SINCE = datetime(2027, 1, 2, 10, 0, tzinfo=UTC)


def message(device_id: str, timestamp: str) -> str:
    return json.dumps(
        {
            "SystemProperties": {"connectionDeviceId": device_id},
            "Body": {"timestamp": timestamp, "sensors": {"TP2": 1.0}},
        }
    )


def container_with(blobs: dict[str, tuple[datetime, str]]) -> MagicMock:
    container = MagicMock()
    container.list_blobs.return_value = [
        SimpleNamespace(name=name, last_modified=modified) for name, (modified, _) in blobs.items()
    ]
    container.download_blob.side_effect = lambda name, encoding: SimpleNamespace(
        readall=lambda: blobs[name][1]
    )
    return container


def test_reader_groups_by_device_and_sorts_by_time():
    content = "\r\n".join(
        [
            message("a", "2027-01-02T10:20:00+00:00"),
            message("b", "2027-01-02T10:10:00+00:00"),
            message("a", "2027-01-02T10:05:00+00:00"),
        ]
    )
    result = read_measurements(
        container_with({"x": (datetime(2027, 1, 2, 10, 21, tzinfo=UTC), content)}), SINCE
    )
    assert [m["timestamp"][11:16] for m in result["a"]] == ["10:05", "10:20"]
    assert len(result["b"]) == 1


def test_reader_ignores_old_files_and_old_measurements():
    container = container_with(
        {
            "old": (datetime(2027, 1, 2, 9, 0, tzinfo=UTC), "must not be read"),
            "new": (
                datetime(2027, 1, 2, 10, 1, tzinfo=UTC),
                message("a", "2027-01-02T09:59:00+00:00"),
            ),
        }
    )
    assert read_measurements(container, SINCE) == {}


def test_selector_reads_all_pages():
    pages = [
        MagicMock(headers={"x-ms-continuation": "next"}, json=lambda: [{"deviceId": "a"}]),
        MagicMock(headers={}, json=lambda: [{"deviceId": "b"}]),
    ]
    with patch("classifier_job.selector.requests.post", side_effect=pages) as post:
        assert select_devices("hub", "metro-compressor", MagicMock()) == ["a", "b"]
    assert "tags.deviceModel = 'metro-compressor'" in post.call_args.kwargs["json"]["query"]


def test_job_fails_visibly(capsys):
    with patch.object(job, "run", side_effect=RuntimeError("no access")):
        with pytest.raises(SystemExit) as exit_info:
            job.main()
    assert exit_info.value.code == 1
    assert json.loads(capsys.readouterr().out)["message"] == "no access"


def test_every_result_contains_its_origin(capsys, monkeypatch):
    monkeypatch.setenv("GIT_COMMIT", "abc123")
    report("result", anomaly=None)
    assert json.loads(capsys.readouterr().out) == {
        "event": "result",
        "classifier": "metro-compressor-classifier",
        "classifierVersion": version("metro-compressor-classifier"),
        "commit": "abc123",
        "anomaly": None,
    }
