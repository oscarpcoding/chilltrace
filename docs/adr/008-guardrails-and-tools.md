# ADR-008: Chatbot safety: guardrails, two lookups, two drafts

> Fictional company for training purposes. All data is simulated.

| Status | Workload | Decisions |
|---|---|---|
| Accepted, 2026-12-28 (CHT-75) | Stopping a tricked or mistaken model from doing harm | D-14, D-49, D-50, D-52 |

## Context

A model can be tricked by a question or by text hidden in a document. No filter catches everything, so the design assumes the model **will** be fooled at some point and limits what that can do.

## Options

| Option | For | Against |
|---|---|---|
| **Bedrock Guardrails, plus tools the back-end runs** | A filter on everything in and out, and a model that holds no permissions | Cost per use, and a round trip for each lookup |
| Guardrails alone | Less code | One missed trick and nothing else stops it |
| Our own checks alone | Free | No help against harmful wording or known tricks |
| Give the model direct access to tools | Fewer steps | A tricked model would use its own permissions |

## Decision

Both layers. The model can only **ask** for one of four things: two read-only lookups (an alert's details, a sensor's status) and two drafts (a part order, an incident report). The back-end checks the person's chain, café and role, then does the work. A manager confirms every draft. Lookups return fixed fields only, never text someone typed.

The guardrail is pinned to a fixed version, and the chatbot's AWS role is refused if it leaves the guardrail out. It uses the UK guardrail profile, whose only destination is London.

## Consequences

- Good: a fooled model can ask for something, but can't do it.
- Good: if the guardrail is unavailable, the chatbot stops.
- Good: repeated blocked attempts raise a security alert.
- Cost: AWS charges for each check, so nothing is switched on before a cost plan.
- **Check again before building:** the profile's destinations, and that Nova works with it in London.

## Requirements served

FR-19, FR-20, FR-29, INF-10, SR-25, SR-27, SR-38, SR-45, SR-70, SR-92, SR-93, SR-94
