# ADR-009: Reading intake: one queue for unchecked readings

> Fictional company for training purposes. All data is simulated.

| Status | Workload | Decisions |
|---|---|---|
| Accepted, 2027-01-01 (CHT-77). Replaces [ADR-002](002-reading-intake.md) | Sensor readings arriving every 5 minutes | D-53, D-54, D-58 |

## Context

ADR-002 gave each chain its own queue, filled by the partner API. Since then, the signature check has moved to the back-end, because the partner API is the part most exposed to outsiders and has no route to the sensor register (D-53). Without the register, the partner API can't know which chain a sensor belongs to, so it can't choose a queue.

Readings must still not be lost if the back-end stops. The target is about 10 readings a second, plus bursts after an outage (INF-02).

## Options

| Option | For | Against |
|---|---|---|
| **One Amazon SQS queue for unchecked readings** | The chain comes only from our own register, after the signature passes | Both chains' raw readings share a queue until they are checked |
| The partner says which chain a reading is for | Keeps one queue for each chain | We would act on an unsigned claim from outside |
| Give the partner API the sensor register | Keeps one queue for each chain | The most exposed part could look up every sensor |
| A stream: Amazon Kinesis Data Streams or Amazon MSK | Built for very high volume, and can be replayed | Solves a volume problem we don't have, as ADR-002 found |

## Decision

One intake queue. Everything in it is treated as untrusted. Only the partner API can add to it, and only the back-end can read it. The back-end checks the signature, finds the chain in the sensor register, and stores the reading under that chain.

A message that can't be processed after a few tries moves to a side queue and raises an alert, so that it can't hold up the others. Only the back-end can read the side queue, and a retried message goes through every check again.

## Consequences

- Good: a stopped back-end delays readings instead of losing them.
- Good: nothing outside ChillTrace chooses a reading's chain.
- Limit: a raw reading holds a sensor ID, a counter, a time and a temperature. It has no names, but the two chains' readings aren't separated until they are checked.
- Limit: the partner is told at once when it is over its limit. A sensor over its own limit is only noticed after the queue, so its readings wait. They aren't refused.
- SQS can deliver a message twice. The database stores each sensor's counter once, so a repeat has no effect.
- **When to look again:** if the rate grows about a hundred times, or several services need to replay the same readings.

## Requirements served

INF-02, FR-01, NFR-06, NFR-10, NFR-25, SR-13, SR-15, SR-42, SR-80, SR-96
