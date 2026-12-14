# Decisions log

Every important decision, newest first. Colleagues read this before they work.

| Date | Decision | Decided by | Why |
| --- | --- | --- | --- |
| 2026-12-14 | Release one is built with Python (FastAPI), Postgres, plain HTML pages with a little JavaScript, and a Python worker for alert timers. Docker Compose is used for building; Kubernetes on the local machine runs the finished app; Terraform sets up the infrastructure; GitHub Actions tests and scans every pull request. Arko is the core scanner, with Trivy and gitleaks in the pipeline (Semgrep optional). The chatbot will use AWS Bedrock with Amazon Nova in London. Its replies, and the sensors, alerts and parts supplier, are simulated; nothing paid is switched on until a cost plan is approved. Closes AS-07 | Enterprise architect (security engineer) | Chosen from the biggest risk, one chain seeing another's data: Postgres can enforce the separation in the database, FastAPI checks every request, and few third-party packages are used. It runs locally for £0. Reasons for each choice are under "Tech stack reasons" below |
| 2026-12-14 | D-07 stays: customer data is stored and processed in the UK, including by the AI. Any exception needs the security engineer's approval | Security engineer | All release-one clients are UK chains, and one location is simpler to check and prove. A company choice, not a legal requirement. Review before signing a client outside the UK |
| 2026-12-09 | The chatbot gets two actions in release one: drafting orders for sensor batteries or parts, and drafting incident reports. It only proposes; a manager confirms. Goes through requirements v3 | Security engineer | A modern AI feature beyond reading, like the class example, while the AI never acts alone |
| 2026-12-08 | Incident runbook: three severity levels tied to the never-accepts; the security engineer leads; the affected chain is told within 24 hours | Security engineer | Nobody has to work out who does what during an incident |
| 2026-12-08 | Threat models done boundary by boundary; agreed changes batched into requirements v3 | Security engineer | Each boundary reviewed carefully; one change-control round instead of many |
| 2026-12-08 | AI team skills: class text kept word for word; ChillTrace additions marked as such | Security engineer | The class version stays recognisable, and our additions are visible |
| 2026-12-08 | The Security requirements page is a map; Jira epic CHT-25 holds the wording and tests | Security engineer | One source of truth, so the two can't drift apart |
| 2026-12-08 | Risk register parked until after Section 1 | Security engineer | Not a Section 1 item; decisions are recorded in Jira meanwhile |
| 2026-12-08 | Backlog shape, Option (a): CHT-25 stays the security requirements epic; functional epics come later from the architect's work packages | Security engineer | Keeps security tests separate from functional ones; follows the TOGAF order |
| 2026-12-08 | Requirements v2 signed off. Covers the baseline only; three open items are excluded until answered | Secure design (security engineer) | Review findings R-01 to R-15 resolved |
| 2026-12-08 | D-10 to D-13: chatbot uses a fixed reviewed document set; emergency support route kept but tightened; other review fixes accepted; 24-hour limits and the audit event list agreed | Secure design (security engineer) | Results of the v1 review |
| 2026-12-08 | D-01 to D-09: personas, top three customer jobs, release-one scope, availability, recovery, £0 cost ceiling, UK residency, NFR targets | Security engineer | Removes assumptions before design |
| 2026-12-04 | Delivery lead sits under the Product owner. The security engineer accepts risks inside the risk appetite; anything above it goes to the CEO | Security engineer | Clear owner for each risk decision |
| 2026-12-03 | Security requirements: 66, one Jira ticket per feature (24) | Security engineer | Matches the class criteria; requirement IDs kept for tracing |
| 2026-12-03 | A second diagram for how ChillTrace is built and run (TB9, TB10) | Security engineer | The app diagram didn't show engineers' and the pipeline's access |
| 2026-12-03 | "Admin" means ChillTrace staff; a chain admin role is added beyond the brief | Founder | The class examples point to staff; chains manage themselves, so our staff need no routine customer access |
| 2026-12-03 | The chain admin verifies inspection documents uploaded by managers. **Replaces** 2026-12-01 "decide after the teacher" | Founder | Separation of duties: the café being inspected can't verify its own report |
| 2026-12-03 | The public API is for the sensor supplier; each reading stays signed by its sensor | Founder | Matches the brief; the partner can't change evidence |
| 2026-12-01 | Text and email alerts built in, but simulated until the demo | Founder | Real alerts later, with no real numbers or costs now |
| 2026-12-01 | **Replaced.** Who uploads inspection PDFs: decide after the teacher answers | Founder | Waiting on the teacher |
| 2026-11-30 | AI chatbot on AWS Bedrock (nothing enabled yet) | Founder | Class requirement; needs a cost plan and approval first |
| 2026-11-30 | Café staff use phone passkeys, with an individual backup PIN | Founder | Ties each record to one person; PIN use is marked lower assurance |
| 2026-11-30 | Org chart: the security engineer and product owner report to the CEO | Founder | Security stays separate from the teams that build |
| 2026-11-25 | Monitor-only: no fridge control | Founder | A compromised platform can't switch off a customer's fridge |
| 2026-11-23 | Company: ChillTrace (class idea #159), with device identity as its focus | Founder | Close to the IoT industry the founder is targeting |

## Tech stack reasons

For the 2026-12-14 tech stack decision (CHT-64). gitleaks stays in the pipeline for secrets. The downsides accepted for each choice are in the Decisions log in Confluence.

| Choice | Why I chose it | What I rejected, and why |
| --- | --- | --- |
| **Python with FastAPI** | Checks incoming data against rules I define, so bad input is refused early. The role, chain and café check can be required on every route. Python also suits the AI and security testing work | Django: more built in, but more than a small API needs |
| **Postgres** | Row-level security lets the database keep the two chains apart, even if the API code has a bug (SR-20) | MySQL: no built-in row-level security. MongoDB: the data is closely linked (chain, café, fridge, alert), which suits a relational database |
| **Plain HTML, little JavaScript** | Fewer third-party packages means fewer ways in through the supply chain. The screens are simple | React: useful for complex screens, but brings many packages to check and update |
| **Python timer worker** | Alert delays and escalations keep running if the website goes down | Timers inside the website: they'd stop when the website stops |
| **Docker Compose (building)** | One command starts everything the same way each time, for £0 | Kubernetes from day one: slower to change and debug while the code is still moving |
| **Kubernetes (running)** | Restarts failed parts automatically. Controls which parts can talk to each other, what each part may do, and who can change the system | Docker Compose only: can't enforce those controls as well. AWS EKS now: costs money before the design is proven |
| **AWS Bedrock with Amazon Nova** | Nova can run entirely in London, which meets the UK-only rule (D-07), and a least-privilege AWS login already exists | Azure AI Foundry: a second cloud to secure. Claude Haiku 5.5 and Sonnet 5.5 on Bedrock: can't be kept in London only (AWS documentation, checked 2026-12-14) |
| **Terraform** | Infrastructure is written as code, so changes are reviewed, scanned and repeatable. It can manage local Kubernetes now and AWS later | Setting things up by hand: no review and no record. AWS CloudFormation or CDK: built mainly for AWS |
| **GitHub Actions** | Built into GitHub, where the code already is. A failed check blocks the merge | Jenkins: a separate server to run, patch and secure |
| **Arko (core scanner)** | Scans my code and its third-party packages in one place, and works inside the AI assistant while I build | Semgrep as the main scanner: the free version doesn't scan packages. It may be added as a second opinion |
| **Trivy** | Checks containers, Terraform and Kubernetes settings before they're merged | Relying on Arko alone: not confirmed that it covers these |

Accepted risks are recorded in the Decisions log in Confluence, not in this public repository.
