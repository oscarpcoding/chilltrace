# ADR-011: Running the chatbot: our own small service

> Fictional company for training purposes. All data is simulated.

| Status | Workload | Decisions |
|---|---|---|
| Accepted, 2027-01-01 (CHT-77) | The steps between a question and an answer | D-30, D-48, D-49, D-52, D-56, D-58 |

## Context

Answering a question takes several steps: check the person, search, call the model, perhaps run a lookup, check the answer, and save the conversation. Something has to run those steps in order. Whatever runs them must not be able to reach chain data if the model is tricked.

## Options

| Option | For | Against |
|---|---|---|
| **Our own chatbot service, with the back-end doing every check** | The chatbot holds no data login. Our rules are ordinary code that we can test | We write and maintain the steps |
| A managed agent service, such as Amazon Bedrock AgentCore | AWS runs the steps | The agent would need its own access to our data or tools, which is a second place to enforce chain separation |
| The back-end calls the model itself | One part fewer | The part with database access would also talk to the model |

## Decision

A small Python service calls the model and returns its answer or its request. The back-end runs every search, lookup and draft with the signed-in person's rights. The chatbot never receives the person's token.

Conversations are kept in PostgreSQL, under the same chain separation as other records. Each person sees only their own. The back-end removes anything that looks like a secret before saving. Earlier messages are checked again, for access and by the guardrail, each time they are sent to the model.

## Consequences

- Good: a tricked chatbot has no login, token or permission to misuse.
- Good: the same separation tests cover conversations.
- Cost: a question crosses between the back-end and the chatbot several times, which adds a little time.
- **Not agreed yet:** how long conversations are kept. 30 days is suggested (AS-05).
- **When:** designed now, built after the signed readings, the red alert and the website.

## Requirements served

FR-14, FR-19, FR-20, FR-21, FR-29, INF-10, SR-26, SR-27, SR-62, SR-81, SR-92, SR-94, SR-97
