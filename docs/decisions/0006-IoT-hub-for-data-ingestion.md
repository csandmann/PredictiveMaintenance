---
status: accepted
decision-makers: csandmann
date: 2026-12-28
depends-on: [0002-Azure-as-cloud-provider.md]
---

# Data ingestion

## Context and Problem Statement

Through which service do device measurements enter the cloud?

## Decision Drivers

- Interface must allow extensions to scale
- Must allow authentication of clients

## Considered Options

* Azure IoT Hub
* Azure Event Hubs
* Direct upload to Blob Storage

## Decision Outcome

Chosen option: "Azure IoT Hub", because it is natively designed for IoT devices (native cloud-to-device, IoT protocol support, device identities). The event hub seems to be designed more for end-user apps with massive data streams.

## More Information

- <https://learn.microsoft.com/en-us/azure/iot-hub/iot-hub-compare-event-hubs>

Related decisions:

* [ADR-0002](0002-Azure-as-cloud-provider.md)
* [ADR-0010](0010-no-passwords.md)
