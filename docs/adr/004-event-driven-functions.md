# ADR-004: Event-driven jobs: two small functions

> Fictional company for training purposes. All data is simulated.

| Status | Workload | Decisions |
|---|---|---|
| Accepted, 2026-12-28 (CHT-75) | Checking a file when it arrives, and noticing a demo that has run too long | D-51, D-52 |

## Context

Two jobs happen now and then, and don't belong in the back-end. An uploaded file could be built to attack whatever opens it. A demo that's left running costs money, and the warning can't depend on the demo's own app.

## Options

| Option | For | Against |
|---|---|---|
| **AWS Lambda** | Runs only when needed. Each function gets its own small set of rights | A second way to run code, with its own packages to scan |
| Inside the back-end | Nothing new to run | The service that holds database access would open untrusted files |
| Another service on EKS | One platform | Runs all day for a job that takes seconds, and stops with the cluster it should be watching |
| A managed scan, such as GuardDuty Malware Protection for S3 | No scanner to maintain | Scans for malware only, not type and size. **To compare before building** |

## Decision

Two Lambda functions. **File check** can read and release files in its own quarantine area, and nothing else. There's one copy per chain, plus one for shared guidance, so a harmful file from one chain can't reach the other's. **Demo expiry** can read end times and send an alert, and has no right to delete.

## Consequences

- Good: a harmful file is opened somewhere with nothing worth stealing.
- Good: the demo alert still works if the cluster has failed.
- Cost: locally, the file check runs in a container with the same code and limits.
- **Still to choose:** what does the scanning.

## Requirements served

INF-25, FR-18, NFR-24, SR-22, SR-95
