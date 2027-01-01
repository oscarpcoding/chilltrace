# ADR-010: Live updates: the page asks again every 30 seconds

> Fictional company for training purposes. All data is simulated.

| Status | Workload | Decisions |
|---|---|---|
| Accepted, 2027-01-01 (CHT-77) | Showing new readings and alerts on an open page | D-55, D-58 |

## Context

A new reading must be on screen within 60 seconds of arriving (NFR-04). Alerts are sent separately and don't depend on an open page (NFR-03).

## Options

| Option | For | Against |
|---|---|---|
| **The page asks for new data every 30 seconds** | No new service or data store. Each request is checked like any other | More requests, and a change can take 30 seconds to appear |
| A live connection (WebSocket, or server-sent events) | Changes appear in a second or two | Open connections have to be recorded, limited and closed when someone loses access. No requirement needs that speed |

## Decision

The page asks again every 30 seconds. There is no live-update service and no store of open connections.

If a refresh fails, the page says how old its data is and stops showing any fridge as healthy. An automatic refresh never counts as activity, so an idle session still ends.

## Consequences

- Good: someone whose access is removed loses the data at the next refresh, because every request checks it again.
- Good: nothing new to run or secure.
- Cost: each open page makes about 2 requests a minute, against a limit of 60 for each user (NFR-22).
- **When to look again:** if a requirement needs changes on screen in under 30 seconds.

## Requirements served

FR-09, NFR-04, NFR-05, NFR-22, SR-17, SR-98
