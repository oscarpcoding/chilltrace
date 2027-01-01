# ChillTrace architecture v2

> Fictional company for training purposes. All data is simulated. This is the production design. It isn't running (D-42).

| Version | Date | Status |
|---|---|---|
| v2.1 | 2027-01-01 | Signed off by the security engineer, 2027-01-01 (CHT-77). Adds the diagrams, and splits TB6 in two: TB6 and the new TB13 |
| v2 | 2027-01-01 | Signed off by the security engineer, 2027-01-01 (CHT-77) |
| v1 | 2026-12-17 to 2027-01-01 | The Level 0, Level 1, App design and high-level design diagrams in `docs/diagrams/`. Kept, and marked superseded by v2 |

**Built so far:** the back-end's health check, and PostgreSQL with chain separation, on the engineer's machine (CHT-69, CHT-70). Everything else here is designed.

## Contents

1. [What changed from v1](#1-what-changed-from-v1)
2. [Diagrams](#2-diagrams)
3. [The path of a question to the AI assistant](#3-the-path-of-a-question-to-the-ai-assistant)
4. [The path of a sensor reading](#4-the-path-of-a-sensor-reading)
5. [Trust boundary crossings](#5-trust-boundary-crossings)
6. [Component catalogue](#6-component-catalogue)
7. [Data, profiles and decision records](#7-data-profiles-and-decision-records)
8. [Gaps and questions](#8-gaps-and-questions)
9. [Traceability](#9-traceability)
10. [Handover to the threat model](#10-handover-to-the-threat-model)

## 1. What changed from v1

| Change | Why | Decisions |
|---|---|---|
| The back-end checks sensor signatures, not the partner API | The partner API is the part most exposed to outsiders | D-53 |
| One intake queue for unchecked readings, not one queue for each chain | The partner API can't know a sensor's chain | D-54, [ADR-009](../adr/009-one-intake-queue.md) |
| An open page asks for new data every 30 seconds | The freshness target is 60 seconds | D-55, [ADR-010](../adr/010-live-updates.md) |
| Chatbot conversations have a named place: PostgreSQL | It was undecided | D-56, [ADR-011](../adr/011-chat-orchestration.md) |
| Every link between parts is encrypted, in every profile | The partner's key would otherwise cross the network in readable form | D-57 |
| The AI model service has its own trust boundary, TB13. TB6 is now only between the back-end and our chatbot | Chains' data leaves our network at that point, so it needs its own checks | [Decision log](../../decisions.md), 2027-01-01 |
| Two new Level 2 views, a component catalogue, one crossings table and full traceability | The documents must match the stack and the AI assistant | D-47 to D-52 |

The platform, the database, the sign-in service, the AI model and the other trust boundaries are the same as in v1.

## 2. Diagrams

| Diagram | Question it answers | Editable file |
|---|---|---|
| [Level 0](v2/chilltrace-v2-level-0.png) | Who and what exchanges data with ChillTrace? | [draw.io](v2/chilltrace-v2-level-0.drawio) |
| [Level 1](v2/chilltrace-v2-level-1.png) | Where does data go inside ChillTrace, and how sensitive is it? | [draw.io](v2/chilltrace-v2-level-1.drawio) |
| [Level 2, AI assistant](v2/chilltrace-v2-level-2-assistant.png) | What happens between a question and an answer? | [draw.io](v2/chilltrace-v2-level-2-assistant.drawio) |
| [Level 2, sensor reading](v2/chilltrace-v2-level-2-reading.png) | How does a reading become evidence? | [draw.io](v2/chilltrace-v2-level-2-reading.drawio) |
| High-level design: [production](v2/chilltrace-v2-high-level-design-production.png) and [local](v2/chilltrace-v2-high-level-design-local.png) | What runs each part on AWS, and in which network tier? What stands in for it locally? | [draw.io](v2/chilltrace-v2-high-level-design.drawio) |

The built-and-run diagrams and the org chart in [docs/diagrams](../diagrams/) stay current.

Classes on every flow: **C** Confidential, **R** Restricted, **I** Internal, as defined in the [data inventory](../data-inventory.md).

## 3. The path of a question to the AI assistant

Designed, and built after the signed readings, the red alert and the website (D-48). The design assumes that the model will be tricked at some point. The risks are from the OWASP Top 10 for LLM Applications 2026.

| Step | What happens | Where | Class | Crosses | Main risk addressed | Requirements |
|---|---|---|---|---|---|---|
| 1 | The website passes on the question with the person's session. The session is checked, then the person's role, chain and café | P4 | C, R | TB1, TB4 | LLM02 Sensitive Information Disclosure | SR-17, SR-33, SR-98 |
| 2 | The person's usage limit and the spend cap are checked | P4 | I | | LLM06 Unbounded Consumption | SR-28 |
| 3 | The question is turned into search numbers by the embedding model | P6, X3 | C | TB6, TB13 | LLM09 Vector and Embedding Weaknesses | SR-81, SR-82 |
| 4 | The back-end searches that person's chain index and shared guidance, and nothing else | P4, D6 | C, I | TB5, TB7 | LLM09 Vector and Embedding Weaknesses | SR-26 |
| 5 | The guardrail checks the question, the extracts and any earlier messages. Earlier messages are first checked again for access | P4, P6, X3 | C | TB6, TB13 | LLM01 Prompt Injection | SR-92 |
| 6 | The model answers, or asks for one of two lookups or two drafts | X3 | C | TB13 | LLM03 Excessive Agency | SR-27, SR-45 |
| 7 | The back-end checks the request and runs it with the person's own rights | P4, D1 | C | TB4, TB5 | LLM03 Excessive Agency | SR-25, SR-70, SR-71, SR-93 |
| 8 | The guardrail checks the whole answer before any of it is shown | P6, X3 | C | TB6, TB13 | LLM07 Misinformation, LLM10 Improper Output Handling | SR-39, SR-92 |
| 9 | The answer is shown as plain text with its sources | P4, P1 | C | TB1 | LLM10 Improper Output Handling | SR-27, SR-33 |
| 10 | The conversation is saved with anything that looks like a secret removed | P4, D1 | C | TB5 | LLM02 Sensitive Information Disclosure | SR-94, SR-97 |
| 11 | An audit entry records that a question was asked, without its text | P4, D3 | R | TB5 | LLM02 Sensitive Information Disclosure | SR-18 |

**Refusal path.** A failed check at any step ends the question there. The person sees one plain message that doesn't say which check refused it. The refusal is logged, and 5 blocked attempts in 10 minutes raise an alert (SR-38). If the guardrail can't be reached, the chatbot stops (SR-92).

**Loading documents** is a separate path. Two ChillTrace Admins approve each document (FR-18, SR-22). It waits in quarantine until the file check passes it (SR-95), and only then is it made searchable. This addresses LLM05 Data and Model Poisoning.

**The other two risks.** LLM04 Supply Chain is addressed by a pinned guardrail and approved models (SR-36, SR-82), and by attack tests after any model change (SR-63). LLM08 Hidden Context Exposure is addressed by keeping secrets out of the hidden instructions (SR-62).

**The chatbot never receives the person's token.** It asks, and the back-end acts with that person's rights. The access limit is the same as if it used the token, but a tricked chatbot has nothing to misuse.

## 4. The path of a sensor reading

Designed, and built next (CHT-70).

| Step | What happens | Where | Class | Crosses | Requirements |
|---|---|---|---|---|---|
| 1 | The sensor signs the reading. The sensor partner relays it | X1 | C | TB3 | SR-11, SR-56 |
| 2 | The partner API checks the partner's credential, the size and the partner's limit | P3 | R, C | TB3 | SR-65, NFR-25 |
| 3 | The original bytes wait in the intake queue, marked as unchecked | D4 | C | TB5 | SR-96, NFR-10 |
| 4 | The back-end looks up the named sensor: registered, not revoked, and belonging to that partner | P4, D1 | C | TB5 | SR-12, SR-14 |
| 5 | The back-end checks the signature against our own copy of the certificate | P4 | C | | SR-42 |
| 6 | Only now is the content read: format, then the sensor's limit | P4 | C | | SR-13, SR-15 |
| 7 | The reading is stored once, under the chain and fridge in our own records. Late or impossible values are marked | P4, D1 | C | TB5, TB7 | SR-13, SR-20, SR-55 |
| 8 | The chain's own timer sees the reading and raises an alert if needed. The chain's own alert sender sends it | P5, P7, D1 | C, I | TB5, TB8 | SR-29, SR-77, SR-79 |

**Refusal path.** A refused reading is removed from the queue and the reason goes in the audit log. A message that can't be processed moves to a side queue and raises an alert. If it is tried again, it goes through every check again (SR-96).

**In the local profile** there is no queue yet. The partner API passes the reading straight to the back-end, and the sensor keeps it until it is stored (CHT-65).

## 5. Trust boundary crossings

| Boundary | What crosses | Class | What is checked | Requirements |
|---|---|---|---|---|
| TB1 Internet to website | Sign-ins, acknowledgements, checks, questions; the person's own data back | C, R | Passkey or PIN, a fresh approval for each submission, all input | SR-01, SR-02, SR-33, SR-35, SR-58 |
| TB2 Internet to admin portal | Inspector and ChillTrace Admin sign-ins; set-up data, or records from invited cafés | C, R | MFA, a separate sign-in, an expiry date | SR-08, SR-66 |
| TB3 Sensor partner to partner API | Signed readings, the partner's credential | C, R | The credential, size and partner's limit. The signature is checked later, by the back-end | SR-65, SR-42, NFR-25 |
| TB4 Front doors and workers to back-end | Requests with the signed-in person's session; order replies | C | Role, chain and café on every request | SR-17, SR-34, SR-37, SR-83 |
| TB5 Services to data | Records, files, audit entries, secrets | C, R, I | Each service's own limited login | SR-20, SR-41, SR-43, SR-44, SR-79 |
| TB5 **Intake queue** (new) | Unchecked readings | C | Only the partner API adds, only the back-end reads. Nothing acts on them until they are checked | SR-96 |
| TB5 **Knowledge-base search** (new row) | Document extracts from the person's own chain, and shared guidance | C, I | The back-end picks the index from the signed-in person, never from the question | SR-26, SR-81 |
| TB5 **Document loading** (new row) | New files from a person | C, I | Two-person approval, quarantine, then type, size and scan | SR-21, SR-22, SR-95 |
| TB6 Back-end to chatbot (ours) | The question, earlier messages, permitted extracts and lookup results out; search numbers, an answer or a request back | C | The back-end sends only what the person may see. Everything that comes back is untrusted, and a request must be on the allow-list | SR-27, SR-81, SR-93 |
| TB7 Between the two chains | Nothing | | The back-end and the database each refuse it | SR-06, SR-17, SR-20, SR-67 |
| TB8 Outbound alerts | Alert texts and emails, with no links or personal details | I | Simulated by default, empty list of allowed contacts | SR-30 |
| TB9 Engineers and the AI coding assistant to AWS | Deployments and settings | R | MFA, least privilege, no standing access to chains' data | SR-64, SR-68, SR-69 |
| TB10 Code to the running app | Images and infrastructure changes | I | Reviewed, scanned, merged, and approved for that run | SR-36, SR-59 |
| TB11 Order sender to parts supplier | Confirmed orders out; replies back | C | Fixed address, exactly what was confirmed, untrusted replies | SR-73, SR-74, SR-75 |
| TB12 The engineer's machine | The local profile | C, R | Not reachable from the network, a written security baseline | SR-84, SR-85, SR-86 |
| TB13 **Model call** (new) Chatbot to Amazon Bedrock (AWS's) | The same data as TB6, and nothing more; search numbers or a reply back | C | The guardrail both ways for the answering model. Approved models in London only. The chatbot's own role, with no access keys | SR-45, SR-82, SR-92 |

## 6. Component catalogue

"Tier" is the network tier in production. Nothing in the private or isolated tiers can be reached from the internet.

### Outside ChillTrace

| ID | Party | Requirements |
|---|---|---|
| X1 | Sensors and the sensor partner | US-10, SR-11, SR-12, SR-56, SR-65 |
| X2 | People: café staff, managers, head-office viewers, chain admins, inspectors, ChillTrace Admins | US-01 to US-19 |
| X3 | Amazon Bedrock in London: Amazon Nova, Titan Text Embeddings V2 and Guardrails | INF-10, NFR-09, SR-45, SR-92 |
| X4 | Alert recipients (simulated) | FR-15, SR-30 |
| X5 | Parts supplier (simulated) | INF-18, FR-19, SR-73 to SR-75 |

### Services

| ID | Component | Runs on | Tier | Requirements |
|---|---|---|---|---|
| P1 | Public website | EKS | Private | INF-08, FR-06 to FR-10, FR-22, NFR-04, NFR-13, NFR-14, NFR-16, SR-33, SR-35, SR-98 |
| P2 | Admin portal | EKS | Private | INF-08, FR-11, FR-12, SR-08, SR-66 |
| P3 | Partner API | EKS | Private | INF-09, FR-01, NFR-25, SR-42, SR-65 |
| P4 | Back-end API | EKS | Private | FR-01 to FR-29 except FR-05 and FR-15, SR-17, SR-25, SR-26, SR-34, SR-37, SR-42, SR-93, SR-97 |
| P5 | Timer, one for each chain | EKS | Private | INF-03, FR-03 to FR-05, FR-25, FR-26, FR-28, NFR-03, SR-29, SR-77, SR-79, SR-80 |
| P6 | Chatbot service | EKS | Private | INF-10, FR-14, FR-29, SR-27, SR-81, SR-82, SR-92 |
| P7 | Alert sender, one for each chain | EKS | Private | INF-11, FR-15, NFR-23, SR-29, SR-30, SR-79 |
| P8 | Order sender | EKS | Private | INF-18, FR-19, SR-73, SR-74, SR-75, SR-83 |
| P9 | File check, one for each chain and one for shared guidance | AWS Lambda | No route to the app or the internet | INF-25, FR-18, FR-23, SR-95 |

### Data stores

| ID | Store | Product | Tier | Requirements |
|---|---|---|---|---|
| D1 | Main database, including conversations | RDS for PostgreSQL | Isolated | INF-04, NFR-07, NFR-11, SR-20, SR-44, SR-97 |
| D2 | File store, with quarantine | Amazon S3, one bucket for each chain | AWS service, private endpoint | INF-05, SR-21, SR-43, SR-95 |
| D3 | Audit log | Amazon S3 with Object Lock | Log archive account | INF-06, FR-13, NFR-08, SR-18 |
| D4 | Intake queue and side queue | Amazon SQS | AWS service, private endpoint | INF-02, NFR-10, SR-80, SR-96 |
| D5 | Secrets | AWS Secrets Manager and KMS | AWS service, private endpoint | INF-15, SR-19 |
| D6 | Search index | pgvector in D1, one for each chain | Isolated | INF-10, SR-26 |

Codes D1 to D6 are data stores. Decisions always have two digits, such as D-42.

### Platform

| ID | Component | Requirements |
|---|---|---|
| H1 | Edge: Route 53, AWS WAF, Shield Standard, certificates | INF-19, NFR-22, SR-58 |
| H2 | Three load balancers, in the public tier | INF-08, INF-09, SR-23, SR-91 |
| H3 | Amazon EKS (Auto Mode), with network rules and one role for each service | INF-20, NFR-06, SR-41 |
| H4 | Network: public, private and isolated tiers, private endpoints, one way out for the order sender only | SR-44, SR-83 |
| H5 | Amazon Cognito, two user pools | INF-07, FR-16, SR-01, SR-02, SR-10, SR-49 |
| H6 | Sensor certificates and register | INF-01, FR-27, SR-11, SR-14 |
| H7 | Backups, under a lock | INF-12, NFR-11, SR-23 |
| H8 | Log archive account: AWS activity log and audit log | INF-06, SR-46 |
| H9 | Security tooling account: GuardDuty, Inspector, Security Hub, Config | SR-38, SR-48, SR-60 |
| H10 | Management account: rules for every account, budget alert | INF-14, INF-16, NFR-18, SR-68 |
| H11 | Alarms and the outside watchdog | INF-12, NFR-01, NFR-02, NFR-17, SR-54, SR-80 |
| H12 | Pipeline, image store and scans | INF-17, INF-22, SR-36, SR-47, SR-59, SR-60 |
| H13 | Terraform modules, with one settings file for each profile | INF-13, INF-21, INF-24, NFR-24, SR-87, SR-89 |
| H14 | The engineer's machine and the AI coding assistant | INF-23, SR-69, SR-84 to SR-86 |
| H15 | Showcase site, static | INF-13, SR-90 |

### Rules that several components share

| Rule | Where it is enforced | Requirements |
|---|---|---|
| Role, chain and café on every record and screen | P4, D1 | SR-04, SR-05, SR-06, SR-07, SR-50, SR-52, SR-53, SR-78 |
| Reading checks, times and order | P4, D1 | NFR-15, SR-03, SR-13, SR-15, SR-51, SR-55 |
| Sensor health and follow-up alerts | P5 | SR-16, SR-76 |
| Joining, leaving and support access | P2, P4, H5 | NFR-19, SR-09, SR-31, SR-57 |
| Chatbot answers, drafts and orders | P4, P6, P8 | SR-28, SR-39, SR-40, SR-62, SR-70, SR-71, SR-72, SR-94 |
| Shared guidance approval | P2, P4, P9 | SR-22 |
| Only monitoring: nothing controls a fridge | P3, P4, X1 | NFR-21, SR-32 |
| Least personal data, and deletion on time | D1, D2, D3 | NFR-12, NFR-20, SR-24, SR-61 |
| Speed | P1, P4, H3 | NFR-05 |
| People's access to AWS | H8, H9, H10 | SR-64 |
| Limits on every workload | H3 | SR-88 |
| Tests before release | H12 | SR-63, SR-67 |

## 7. Data, profiles and decision records

| Topic | Where |
|---|---|
| Every kind of data, with its owner, class, chain key and retention | [Data inventory](../data-inventory.md), entity catalogue |
| Production and demo, setting by setting | [Deployment profiles](../deployment-profiles.md) |
| Why each main choice was made | [Decision records](../adr/README.md) |
| What the system must do | [Requirements v12](../requirements/2027-01-01_requirements_v12.md) |

## 8. Gaps and questions

| # | Question | Answer or owner |
|---|---|---|
| 1 | Do the AI models run in London without cross-region inference? | **Yes**, checked 2027-01-01. AWS lists Nova Micro, Lite and Pro, and Titan Text Embeddings V2, as running inside London |
| 2 | Will those models still be offered when the chatbot is built? | Open. AWS's earliest possible retirement dates have passed. The newer Nova 2 Lite reaches London only through a global profile, which SR-45 refuses |
| 3 | Does Nova work with the UK guardrail profile? | Open. Confirm before the chatbot is built |
| 4 | When is the chatbot built? | After the signed readings, the red alert and the website (D-48) |
| 5 | What scans uploaded files? | Open. Choose before the file check is built |
| 6 | How long is each kind of data kept? | Open (AS-05). The entity catalogue marks each one that isn't agreed |
| 7 | How does one passkey both sign someone in and approve each submission? | Open (AS-11). Answer when sign-in is built |
| 8 | How is a moved or covered sensor noticed, and who signs sensor updates? | Open (AS-08, AS-09) |
| 9 | How does the pipeline deploy safely to AWS? | Open. Tracked on CHT-73, before any AWS deployment |
| 10 | How long can readings wait in the intake queue? | Open. It must be longer than the longest outage we plan for |
| 11 | How long can a session be idle before it ends? | Open. Set when sign-in is built (SR-98) |
| 12 | Can a full day's readings from 3,000 fridges be resent in time? | Open. Load test before growing to that size (NFR-06, NFR-10, NFR-25) |

## 9. Traceability

The [traceability table](2027-01-01_traceability_v2.md) lists every user story, requirement and decision with the parts and documents that cover it. It was built from this document and requirements v12 by a script, which stops if one is missing. It has to be rebuilt when either document changes.

## 10. Handover to the threat model

In this order, AI path first. This list names topics only. Findings and accepted risks are kept in Confluence.

1. The AI assistant's path, steps 1 to 11, with the OWASP Top 10 for LLM Applications 2026 and MITRE ATLAS.
2. Stored conversations: who can read them, and deletion (SR-94, SR-97).
3. Document loading, from upload to searchable (SR-22, SR-95).
4. The intake queue and the side queue (SR-96).
5. The partner API, now that it no longer checks signatures (SR-42, SR-65).
6. The 30-second refresh (SR-98).
7. Encryption between parts, and who issues the certificates (D-57).
8. The rest of the AWS design, before the first demo (CHT-66).
