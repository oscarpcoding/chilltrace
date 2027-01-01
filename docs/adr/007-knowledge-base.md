# ADR-007: Knowledge base: our own search in PostgreSQL

> Fictional company for training purposes. All data is simulated.

| Status | Workload | Decisions |
|---|---|---|
| Accepted, 2026-12-28 (CHT-75) | Finding the right document extracts for a question | D-10, D-18, D-30, D-47, D-52 |

## Context

The chatbot answers from approved documents. Each chain has its own, and some guidance is shared. If the wrong extract reaches the model, no later check can take it back.

## Options

| Option | For | Against |
|---|---|---|
| **pgvector in PostgreSQL, searched by the back-end** | One index per chain, behind the same separation rules as everything else | We write and tune the search ourselves |
| Amazon Bedrock Knowledge Bases | AWS manages the search, and AWS recommends it for new work | A second service that can read every chain's documents, with separation by a filter on each request |
| Let the chatbot search | Simplest | A tricked chatbot could search anything |

## Decision

The back-end searches the signed-in person's chain index plus shared guidance, before the chatbot sees anything. This **is** our knowledge base; the managed one isn't used.

Searching by meaning needs an AI model that turns text into numbers (an embedding). Only the chatbot service may call it, so the back-end still has no access to AI. The back-end picks which chain's index to search.

## Consequences

- Good: chain separation stays in one place, with one set of tests.
- Good: the chatbot has no way to ask for another chain's documents.
- Cost: search quality is ours to test.
- **Check again before building:** the embedding model is offered in London (Titan Text Embeddings V2 was, when checked on 2026-12-14 and 2027-01-01).

## Requirements served

INF-10, FR-14, FR-18, FR-23, SR-26, SR-81
