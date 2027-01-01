# ADR-002: Reading intake: one queue per chain, not a stream

> Fictional company for training purposes. All data is simulated.

| Status | Workload | Decisions |
|---|---|---|
| **Superseded by [ADR-009](009-one-intake-queue.md)**, 2027-01-01. Accepted 2026-12-28 (CHT-75) | Sensor readings arriving every 5 minutes | D-28, D-47 |

## Context

Readings must not be lost if the back-end stops. The design target is 50 chains and 3,000 fridges, which is about 10 readings a second, plus bursts after an outage (INF-02). Today's two simulated chains have 100 fridges, or about one reading every 3 seconds.

## Options

| Option | For | Against |
|---|---|---|
| **Amazon SQS, one queue per chain** | Holds readings until they're processed. Each queue has its own access rule, so the chains stay apart | A message is gone once it's processed, so it can't be replayed from the queue |
| Amazon Kinesis Data Streams or Amazon MSK | Built for very high volume. Several services can read, and replay, the same data | Solves a volume problem we don't have, and adds something to run and secure |
| Straight into the back-end | Simplest | A stopped back-end loses readings |

## Decision

One SQS queue per chain. No stream.

## Consequences

- Good: a stopped back-end delays readings instead of losing them.
- Good: a mistake in one chain's queue can't show another chain's readings.
- Limit: replaying old readings means using the database, not the queue.
- **When to look again:** if the rate grows about a hundred times, or several services need to replay the same readings.

## Requirements served

INF-02, FR-01, NFR-06, NFR-10, SR-80
