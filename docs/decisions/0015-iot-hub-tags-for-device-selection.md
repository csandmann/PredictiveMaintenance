---
status: accepted
decision-makers: csandmann
date: 2027-01-02
depends-on: [0006-IoT-hub-for-data-ingestion.md]
---

# Device selection

## Context and Problem Statement

The classifier only works for a single device model. How does it know which devices to evaluate?

## Decision Drivers

- Must allow to select devices by device model
- Must allow to enable predictive maintenance per device
- Must be simple to implement

## Considered Options

1. Tags in the Azure IoT Hub
2. Separate database

## Decision Outcome

Chosen option: "1. Tags in the Azure IoT Hub", because the IoT Hub already knows every device, so no additional resource is needed. The device model and a flag for predictive maintenance are stored as tags for each device. If more data about the devices is needed later (e.g. customers or maintenance history), a database can replace the tags later.

## Pros and Cons of the Options

### Tags in the Azure IoT Hub

* Good, because devices and their tags are kept in one place
* Good, because tags can be changed without a new release of the classifier
* Bad, because tags are not available in the basic tier of the IoT Hub
* Bad, because a changed tag can take some minutes to show up in a query

### Separate database

* Good, because it can store any data about a device
* Good, because it could connect to an already existing database of devices
* Bad, because it requires an additional resource
* Bad, because the devices need to be kept in sync with the IoT Hub

## More Information

- <https://learn.microsoft.com/en-us/azure/iot-hub/query-twins>
- <https://learn.microsoft.com/en-us/azure/iot-hub/iot-hub-scaling>

Related decisions:

* [ADR-0006](0006-IoT-hub-for-data-ingestion.md)
* [ADR-0007](0007-time-based-classifier-trigger.md)
* [ADR-0012](0012-build-only-public-interface-for-scale.md)
