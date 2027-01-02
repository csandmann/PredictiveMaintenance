"""Command line interface: sends measurements to the Azure IoT Hub."""

import argparse
import os
import sys
import time
from datetime import UTC, datetime
from pathlib import Path

from azure.iot.device import IoTHubDeviceClient, Message
from dotenv import find_dotenv, load_dotenv

from simulator.replay import ROW_INTERVAL_SECONDS, create_message, read_rows

CONNECTION_STRING_NAME = "DEVICE_CONNECTION_STRING"


def parse_arguments() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Replay MetroPT-3 to the Azure IoT Hub")
    parser.add_argument("csv_file", type=Path, help="Path to the MetroPT-3 CSV file")
    parser.add_argument(
        "--start",
        type=datetime.fromisoformat,
        help="First time in the dataset to send, e.g. 2020-04-18T00:00 (default: first row)",
    )
    parser.add_argument("--count", type=int, default=10, help="Number of messages (default: 10)")
    parser.add_argument(
        "--interval",
        type=float,
        default=ROW_INTERVAL_SECONDS,
        help="Seconds between two messages (default: 10, as in the dataset)",
    )
    return parser.parse_args()


def main() -> None:
    arguments = parse_arguments()
    load_dotenv(find_dotenv(usecwd=True))
    connection_string = os.environ.get(CONNECTION_STRING_NAME)
    if not connection_string:
        sys.exit(f"Value to {CONNECTION_STRING_NAME} is missing. Add it to the .env file.")
    if not arguments.csv_file.is_file():
        sys.exit(f"File not found: {arguments.csv_file}")

    client = IoTHubDeviceClient.create_from_connection_string(connection_string)
    client.connect()
    try:
        rows = read_rows(arguments.csv_file, arguments.start, arguments.count)
        for number, row in enumerate(rows, start=1):
            if number > 1:
                time.sleep(arguments.interval)
            # Without these two settings, the IoT Hub stores the content as Base64
            message = Message(
                create_message(row, datetime.now(UTC)),
                content_encoding="utf-8",
                content_type="application/json",
            )
            client.send_message(message)
            print(f"{number}/{arguments.count} sent ({row['timestamp']})")
    except KeyboardInterrupt:
        print("Stopped")
    finally:
        client.shutdown()
