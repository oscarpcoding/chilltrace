# ADR-001: Container platform: Amazon EKS

> Fictional company for training purposes. All data is simulated.

| Status | Workload | Decisions |
|---|---|---|
| Accepted, 2026-12-28 (CHT-75) | Long-running services: the back-end, website, admin portal, chatbot, alert timers and senders | D-22, D-42, D-47 |

## Context

ChillTrace runs several services all day. Each one needs its own identity, its own network rules and automatic restarts. The same setup has to run on a laptop for £0.

## Options

| Option | For | Against |
|---|---|---|
| **Amazon EKS (Auto Mode)** | Kubernetes on AWS. Locked-down nodes, network rules by domain name, one role per service | The cluster costs about $73 a month before anything runs on it |
| Amazon ECS on Fargate | No cluster charge, less to learn | The setup can't run on a laptop, so local and production would differ |
| Functions for everything | Nothing runs when nobody uses it | The alert timers run all the time, and every service would need rewriting |

## Decision

EKS with Auto Mode, for every long-running service. ECS isn't used anywhere, so there's one platform to secure.

## Consequences

- Good: the same Kubernetes files run on the laptop and on AWS.
- Good: network rules decide which service can talk to which.
- Cost: Kubernetes has more to learn and to patch than ECS.
- Cost: it can't be left running for £0, so AWS is only for demos (NFR-18).

## Requirements served

INF-20, NFR-18, SR-79, SR-89
