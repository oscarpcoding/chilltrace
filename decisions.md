# Decisions log

Every important decision, newest first. Colleagues read this before they work.

| Date | Decision | Decided by | Why |
| --- | --- | --- | --- |
| 2026-12-03 | Security requirements: 66, one Jira ticket per feature (24) | Security engineer | Matches the class criteria; requirement IDs kept for tracing |
| 2026-12-03 | A second diagram for how ChillTrace is built and run (TB9, TB10) | Security engineer | The app diagram didn't show engineers' and the pipeline's access |
| 2026-12-03 | "Admin" means ChillTrace staff; a chain admin role is added beyond the brief | Founder | The class examples point to staff; chains manage themselves, so our staff need no routine customer access |
| 2026-12-03 | The chain admin verifies inspection documents uploaded by managers | Founder | Separation of duties: the café being inspected can't verify its own report |
| 2026-12-03 | The public API is for the sensor supplier; each reading stays signed by its sensor | Founder | Matches the brief; the partner can't change evidence |
| 2026-12-01 | Text and email alerts built in, but simulated until the demo | Founder | Real alerts later, with no real numbers or costs now |
| 2026-11-30 | AI chatbot on AWS Bedrock (nothing enabled yet) | Founder | Class requirement; needs a cost plan and approval first |
| 2026-11-30 | Café staff use phone passkeys, with an individual backup PIN | Founder | Ties each record to one person; PIN use is marked lower assurance |
| 2026-11-25 | Monitor-only: no fridge control | Founder | A compromised platform can't switch off a customer's fridge |
| 2026-11-24 | A collaboration-tool access limit is accepted as a risk and tracked in Jira | Security engineer | Paid feature; checked that it isn't publicly readable |
| 2026-11-23 | Company: ChillTrace (class idea #159), with device identity as its focus | Founder | Close to the IoT industry the founder is targeting |
