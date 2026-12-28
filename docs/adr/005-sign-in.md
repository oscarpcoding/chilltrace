# ADR-005: Sign-in: Amazon Cognito, called only by our server

> Fictional company for training purposes. All data is simulated.

| Status | Workload | Decisions |
|---|---|---|
| Accepted, 2026-12-28 (CHT-75) | Café chain users on the website, and ChillTrace staff on the admin portal | D-36, D-40, D-41 |

## Context

Sign-in must use passkeys, and the two front doors must stay separate. Building sign-in ourselves would be the riskiest code in the project.

## Options

| Option | For | Against |
|---|---|---|
| **Amazon Cognito, two user pools** | Passkeys, and a token from one pool isn't valid in the other | Doesn't cover the shared café device's PIN |
| One pool with groups | Less to set up | One mistake in a group check opens the admin portal |
| Our own sign-in | Full control | Easy to get wrong, with the worst result |

## Decision

Two Cognito user pools. Only our server calls Cognito, and its ready-made pages aren't used. The café-device PIN stays in our back-end.

## Consequences

- Good: passkeys can't be phished like a password.
- Cost: we build our own sign-in pages.
- **Still open:** how one phone passkey both signs in and approves a submission, and which product runs sign-in locally (AS-11).

## Requirements served

INF-07, SR-01, SR-02, SR-17, SR-38, SR-66
