# Deployment profiles

> Fictional company for training purposes. All data is simulated, in every profile.

| Version | Date | Status | Change |
|---|---|---|---|
| v1 | 2026-12-28 | Signed off by the security engineer, 2026-12-28 (CHT-72) | First version (D-42 to D-46) |
| v1.1 | 2026-12-28 | Signed off by the security engineer, 2026-12-28 (CHT-75) | Adds the chatbot's guardrail and the file check (D-50 to D-52) |
| v1.2 | 2026-12-28 | Signed off by the security engineer, 2026-12-28 (CHT-76) | Wording only: "simulated" used throughout |

ChillTrace is **designed for production, built by me, deployed on demand for demonstration**.

There is one architecture and one codebase. The diagrams, requirements and decisions describe production. A profile changes settings such as size and number of copies. It never changes the design, and it never switches security off.

## The four profiles

| | Production | Demo | Showcase | Local |
|---|---|---|---|---|
| **What it is** | The full design (high-level design, page 2) | The same Terraform modules, small, on AWS | A static website: screens with simulated data, the recorded walkthrough and the diagrams | The app on the engineer's machine |
| **Status** | Documented, not run | Not built yet | Not built yet | The first part runs today (CHT-69) |
| **When it runs** | Never, for this project | Created before a demo, destroyed after it | Always on | While building and testing |
| **AWS accounts** | Four: management, production, log archive, security tooling | One | None | None |
| **Who deploys** | The pipeline, from merged `main`, after approval | The same, with the engineer's approval for that run | The pipeline, from merged `main` | The engineer |
| **Cost** | Not priced. Never paid for | Not priced. Needs an approved cost plan and a budget alert first (NFR-18) | £0 (GitHub Pages) | £0 |

## What the demo changes, and why

| Change from production | Why | Risk accepted |
|---|---|---|
| One AWS account instead of four | Four accounts are slow to create and remove for a few hours' use | **Security.** Someone who took over the account could reach the app, its logs and the security tools together. Limited by simulated data, a short life and the log lock (D-45) |
| One copy of each part and of the database, in one zone where AWS allows it | Cost | Availability only: a failure during the demo stops it. The recorded walkthrough is the fallback |
| Small sizes, low request volume | Cost | Speed only. NFR-05 and NFR-06 aren't proven by the demo |
| Shortest lock period on logs and backups | The demo has to be removable | Evidence is kept for a short time only. Logs under a lock can't be deleted until it ends, so teardown may finish a day or more later |

## Security that is the same everywhere it applies

These are fixed in the code or the shared modules. No profile has a setting for them (SR-89).

- Sign-in with a passkey, and a fresh approval for each submission
- Role, chain and café checks on every request
- Chain separation in the database, with a limited login for each service
- Encryption in transit and at rest
- Audit log that the app can add to but not change
- Secrets kept out of code, with each service reading only its own
- Containers without root, with restricted rights and network rules
- Simulated alerts, supplier and data

The showcase has no sign-in, back-end, database, keys or link to the app, so there is nothing for these to protect (SR-90).

## Where local can't match production

Written down so that they are never mistaken for the design.

| Difference | Why | What covers it |
|---|---|---|
| Backups can't be locked against the engineer | The engineer controls the machine | D-38. No ChillTrace service can delete a backup. Demo and production have the lock |
| The engineer could read the data | The engineer runs the platform | SR-64. Simulated data only |
| The audit log and the app are on one machine | There is only one machine | The app's login can't change the log. Demo and production keep it in a locked store |
| Disk encryption comes from the machine, not the app | There is no cloud key service | SR-86: disk encryption is checked before each demo |
| A small front container stands in for the load balancers | AWS load balancers don't run locally | It holds no secrets and can't reach the database |
| The chatbot's replies and its guardrail are simulated | AWS charges for both | The same code path runs, with a stand-in. Real replies can't be switched on without the real guardrail (SR-92) |
| The file check runs in a container instead of AWS Lambda | Lambda runs on AWS | The same code, with the same limits: quarantine only, no internet (SR-95) |
| **To fix:** browser to front container, and front container to back-end, aren't encrypted | Only the health check exists so far | Must be done before sign-in is built |

## Rules for running a demo

1. Nothing is created or deleted in AWS without the engineer's approval for that run.
2. The cost plan is approved and the budget alert is set first. An alert warns; it doesn't stop spending.
3. AWS accepts the pipeline only from this repository, on `main`, after approval, with short-lived credentials (SR-59).
4. Only approved addresses can reach the demo. The list starts empty (SR-91).
5. Everything is tagged `Project=ChillTrace` and `Profile=demo`, and has an end time. A scheduled check alerts the engineer once it passes. It deletes nothing itself.
6. One command removes it all, followed by a check for leftovers that still cost money (NFR-24).

## Still to do

| Item | When |
|---|---|
| Terraform modules, with one settings file per profile | When the infrastructure is written |
| Cost of a demo, from the AWS Pricing Calculator | Before the first demo (CHT-66) |
| Threat model of the rest of the AWS design, including the one-account demo | Before the first demo (CHT-66) |
| Demo plan: script, checks beforehand, smoke test, recorded fallback | Once there is a website to show |
| Exact lock periods and what teardown can't remove at once | Checked against AWS's documentation when the modules are written |
