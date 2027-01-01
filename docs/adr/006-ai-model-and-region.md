# ADR-006: AI model: Amazon Nova on Bedrock, London only

> Fictional company for training purposes. All data is simulated.

| Status | Workload | Decisions |
|---|---|---|
| Accepted, 2026-12-28 (CHT-75) | Answering food safety questions and suggesting drafts | D-07, D-22, D-29 |

## Context

Questions and document extracts are chain data, so they must stay in the UK (D-07). The chatbot must not hold a long-lived key.

## Options

| Option | For | Against |
|---|---|---|
| **Amazon Nova on Amazon Bedrock** | Listed as running inside London. Uses short-lived AWS credentials | Fewer models to choose from |
| Claude on Amazon Bedrock | Strong answers | Couldn't be kept in London only when checked on 2026-12-14 |
| A model we host | Full control of the data | Expensive to run, and ours to patch |

## Decision

Amazon Nova in London, called only by the chatbot service. Replies are simulated until a cost plan is approved.

## Consequences

- Good: questions don't leave the UK.
- Good: there's no key to steal.
- Cost: a change of model needs the chatbot's security tests again (SR-63).
- **Checked again 2027-01-01:** AWS lists Nova Micro, Lite and Pro as running inside London, with no cross-region profile needed.
- **Risk:** the dates AWS gave as the earliest these models could be retired have passed. The newer Nova 2 Lite can be reached from London only through a global profile, which SR-45 refuses. Check again before building.

## Requirements served

INF-10, NFR-09, NFR-18, SR-28, SR-45, SR-63, SR-82
