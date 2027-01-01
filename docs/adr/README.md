# Architecture decision records

> Fictional company for training purposes. All data is simulated.

One page for each main choice: why it was needed, what else was considered and what it costs us. They describe the production design. A demo is that design made small, and nothing is created on AWS without an approved cost plan (D-42).

The dated log of every decision is [decisions.md](../../decisions.md). The D, SR, INF, FR, NFR and AS numbers are explained in [How to read the requirement IDs](../requirements/README.md).

| Record | Kind of work | Decision |
|---|---|---|
| [ADR-001](001-container-platform.md) | Long-running services: the back-end, website, admin portal, chatbot, alert timers and senders | Amazon EKS |
| [ADR-002](002-reading-intake.md) | Sensor readings arriving every 5 minutes | One queue per chain, not a stream. **Superseded by ADR-009** |
| [ADR-003](003-relational-database.md) | Chains, cafés, fridges, readings, alerts and users | PostgreSQL, with chain separation in the database |
| [ADR-004](004-event-driven-functions.md) | Checking a file when it arrives, and noticing a demo that has run too long | two small functions |
| [ADR-005](005-sign-in.md) | Café chain users on the website, and ChillTrace staff on the admin portal | Amazon Cognito, called only by our server |
| [ADR-006](006-ai-model-and-region.md) | Answering food safety questions and suggesting drafts | Amazon Nova on Bedrock, London only |
| [ADR-007](007-knowledge-base.md) | Finding the right document extracts for a question | our own search in PostgreSQL |
| [ADR-008](008-guardrails-and-tools.md) | Stopping a tricked or mistaken model from doing harm | guardrails, two lookups, two drafts |
| [ADR-009](009-one-intake-queue.md) | Sensor readings, before they are checked | one intake queue |
| [ADR-010](010-live-updates.md) | Showing new readings and alerts on an open page | the page asks again every 30 seconds |
| [ADR-011](011-chat-orchestration.md) | The steps between a question and an answer | our own small service |

A replaced record is never deleted. It is marked "superseded by" its replacement.

**Rule for new services:** no service without a requirement it serves. If it replaces something that works, its record must show why the work needs it (D-47).
