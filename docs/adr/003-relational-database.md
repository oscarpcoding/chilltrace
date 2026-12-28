# ADR-003: Records: PostgreSQL, with chain separation in the database

> Fictional company for training purposes. All data is simulated.

| Status | Workload | Decisions |
|---|---|---|
| Accepted, 2026-12-28 (CHT-75) | Chains, cafés, fridges, readings, alerts and users | D-22, D-28 |

## Context

The records are closely linked. The failure that would end the company is one chain seeing another's data, so separation can't depend on the app's code alone.

## Options

| Option | For | Against |
|---|---|---|
| **Amazon RDS for PostgreSQL** | Row-level security makes the database itself refuse another chain's rows | It's a server size to choose and pay for, even when quiet |
| Amazon Aurora PostgreSQL | Same rules, grows further | More than this size needs |
| Amazon DynamoDB | No server to size | The data is relational, and there's no row-level security |

## Decision

RDS for PostgreSQL in production, and the same version of PostgreSQL in a container locally. Each service has its own limited login. No service signs in as the owner.

## Consequences

- Good: a bug in the app still can't return another chain's rows.
- Good: the same separation tests run locally and on AWS.
- Cost: every new table needs its own rule, so a test must fail if one is missing (NFR-07).

## Requirements served

INF-04, NFR-07, SR-20, SR-79
