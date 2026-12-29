---
status: accepted
decision-makers: csandmann
date: 2026-12-29
depends-on: [0006-IoT-hub-for-data-ingestion.md, 0007-time-based-classifier-trigger.md]
---

# Measurement storage

## Context and Problem Statement

Where and in which format do we store the measurements until the classifier reads them?

## Decision Drivers

- Must keep the measurements at least until the next classifier run
- Must be simple to implement
- Should keep the raw measurements for later training

## Considered Options

1. Azure Blob Storage, JSON files written by the IoT Hub
2. IoT Hub only (built-in message buffer)
3. Database (e.g. Azure SQL)

## Decision Outcome

Chosen option: "1. Azure Blob Storage, JSON files written by the IoT Hub", because the IoT Hub can write the files without any code of ours, and the raw measurements are kept. However, the classifier needs to find and filter the relevant files itself.

## Pros and Cons of the Options

### Azure Blob Storage, JSON files written by the IoT Hub

* Good, because no additional service needs to be developed
* Good, because JSON files are easy to read and to debug
* Bad, because JSON needs more space than a binary format
* Bad, because files cannot be queried like a database

### IoT Hub only (built-in message buffer)

* Good, because it requires no additional resource
* Bad, because messages are deleted after seven days at the latest

### Database (e.g. Azure SQL)

* Good, because time ranges can be queried directly
* Bad, because it requires an additional service which writes the messages to the database

## More Information

- <https://learn.microsoft.com/en-us/azure/iot-hub/iot-hub-devguide-endpoints>
- <https://learn.microsoft.com/en-us/azure/iot-hub/iot-hub-devguide-messages-read-builtin>

Related decisions:

* [ADR-0006](0006-IoT-hub-for-data-ingestion.md)
* [ADR-0007](0007-time-based-classifier-trigger.md)
* [ADR-0012](0012-build-only-public-interface-for-scale.md)
