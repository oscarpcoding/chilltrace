# ChillTrace requirements v1

> Fictional company for training purposes. All data is simulated.

| Version | Owner | Scope | Sign-off |
|---|---|---|---|
| v1 (draft, 2026-12-08) | Product owner (skill), directed by the security engineer | Release one | **Not signed off** |

Sources read: company.md, Confluence Company story v4, Team roles, Data inventory v1, App design, epic CHT-25 and stories CHT-26 to CHT-49 (titles and security requirements SR-01 to SR-66). Not yet checked line by line: each story's full acceptance criteria in Jira.

Status key: **Agreed** (follows a user decision), **Draft** (proposed, needs the user's OK), **Open (AS-xx)** (depends on an open assumption). Priority: MoSCoW for release one.

## Decisions (D-xx)

| ID | Decision | Date |
|---|---|---|
| D-01 | Personas: all 8 (P-01 to P-08), including the sensor partner (system actor) and the AI chatbot (AI actor) | 2026-12-08 |
| D-02 | Top three customer jobs: (1) know at once when a fridge goes out of range and act in time; (2) prove to an inspector what happened and how staff responded; (3) see every café's status in one place | 2026-12-08 |
| D-03 | Release one: Must = sensor readings and health, alerts with escalation, acknowledgements and actions, manual checks, head-office view, chain admin, inspector read-only, audit log, chain separation. Should = chatbot answering from documents. Later = chatbot incident drafting, inspection PDF upload and verify, exports, real text and email | 2026-12-08 |
| D-04 | Availability: alerting and recording 99.9% a month; dashboard 99.5% a month | 2026-12-08 |
| D-05 | Recovery: no lost readings (sensors hold 24 hours offline and resend); database RPO 15 minutes, RTO 4 hours | 2026-12-08 |
| D-06 | Cost ceiling: £0 until the user approves a cost plan; a budget alert is set before anything is deployed | 2026-12-08 |
| D-07 | Residency: customer data stored in the UK (London region); the chatbot's processing region chosen on purpose and recorded; any non-UK exception needs the user's yes | 2026-12-08 |
| D-08 | AS-01 to AS-04 agreed: a reading every 5 minutes; silent after 3 missed readings (15 minutes); staff on their own phones (or the café's registered device for the PIN), others on phone or laptop; growth to 50 chains and 3,000 fridges without redesign | 2026-12-08 |
| D-09 | NFR targets agreed: red alert within 60 seconds of its delay ending (NFR-03); dashboard freshness within 60 seconds (NFR-04); 95% of pages under 2 seconds (NFR-05); WCAG 2.2 AA (NFR-13); UTC storage, UK display, 0 clock-change errors (NFR-15); on-call alerted within 5 minutes of a failure (NFR-17) | 2026-12-08 |
| Earlier | Monitor-only; red never above 8°C; alert delay cap 30 minutes; escalation after 15 minutes; passkeys with individual backup PIN; Admin = ChillTrace staff plus a chain admin role; chain admin verifies inspection PDFs; partner relays sensor-signed readings; alerts simulated until the demo (all in `decisions.md`) | 2026-11-25 to 2026-12-03 |

## Assumptions (AS-xx)

| ID | Assumption | Why it matters | Status |
|---|---|---|---|
| AS-01 | A sensor sends a reading every 5 minutes | Sets data volume, freshness and the "silent sensor" timer | Agreed (D-08) |
| AS-02 | A sensor counts as silent after 3 missed readings (15 minutes) | Sets the sensor-health alert | Agreed (D-08) |
| AS-03 | Staff use their own phones (or the café's registered device for the PIN); managers and head office use phone or laptop | Sets mobile-first design and browser support | Agreed (D-08) |
| AS-04 | Growth to 50 chains and 3,000 fridges without redesign | Sets scalability | Agreed (D-08) |
| AS-05 | Retention periods are set by the DPO after checking official food safety guidance | Blocks NFR-12 | Open (owner: DPO) |
| AS-06 | Who approves shared guidance (SR-22) | Blocks the shared guidance requirement | Open (owner: teacher) |
| AS-07 | The chatbot's model is offered in the London region | Decides whether a D-07 exception is needed | Open (owner: architect) |

## Personas (P-xx)

| ID | Persona | Goal | Pain today | Can see | Can't see |
|---|---|---|---|---|---|
| P-01 | Café staff | Log checks and respond to alerts quickly on shift | Paper log, forgotten checks, blamed for gaps | Own café's fridges, alerts and checks | Other cafés, settings, users |
| P-02 | Café manager | Keep stock safe and the café running | Overnight failures found too late; lost deliveries | Own café, including staff actions and repairs | Other cafés and other chains |
| P-03 | Head-office viewer (food safety or compliance) | Know every café is safe and prove it | Can't see sites without visiting; paper can't prove timing | Every café in own chain, read-only | Other chain; changing anything |
| P-04 | Chain admin | Manage own chain's users, sensors and alert limits | Manual set-up, leavers keeping access | Own chain's configuration and audit entries | Other chain; platform settings |
| P-05 | Inspector | Check records for named cafés during an inspection | Paper logs that may be back-filled | Invited cafés only, read-only, until expiry | Anything else; changing records |
| P-06 | ChillTrace Admin | Set up chains, sensors and partners safely | Risk of over-privileged staff | Platform settings | Customer data without the chain's approval |
| P-07 | Sensor partner (system) | Deliver its sensors' readings reliably | n/a | Its own sensors' delivery status | Any reading content to change; other partners' sensors |
| P-08 | AI chatbot (AI actor) | Answer food safety questions from approved documents | n/a | What the asking user may see, filtered by chain, café and role first | Other chains; anything it could act on alone |

## User stories (US-xx)

| ID | Story | Acceptance criteria (Given/When/Then, incl. an unhappy path) | Feature | Priority | Status |
|---|---|---|---|---|---|
| US-01 | As a café manager, I want an alert when a fridge goes above its limit, so that I can save the stock | Given a fridge over 8°C past its delay, when the reading arrives, then a red alert reaches the manager. **Unhappy:** given no acknowledgement in 15 minutes, then it escalates to head office | CHT-29 | Must | Agreed |
| US-02 | As café staff, I want to acknowledge an alert and record the action with my passkey, so that it's on record as mine | Given an open alert at my café, when I approve with my passkey, then the record shows my name and the server time. **Unhappy:** given a PIN entered on another café's device, then it's refused | CHT-26, 29 | Must | Agreed |
| US-03 | As café staff, I want to log opening and closing checks, so that the paper log isn't needed | Given my café, when I submit a check, then the server sets the time. **Unhappy:** given I try to set a time myself, then it's refused | CHT-28 | Must | Agreed |
| US-04 | As a café manager, I want to mark a repair in progress, so that head office knows it's being handled | Given a red fridge, when I log a repair, then the fridge stays red and reviews are scheduled. **Unhappy:** given a review is missed, then head office is told | CHT-30 | Must | Agreed |
| US-05 | As a head-office viewer, I want one view of all my chain's cafés, so that I can spot problems without visiting | Given I belong to chain A, when I open the view, then I see every chain A café. **Unhappy:** given a request for a chain B café, then nothing is returned | CHT-35 | Must | Agreed |
| US-06 | As a chain admin, I want to add and remove users, so that leavers lose access | Given a leaver, when I remove them, then their passkey and PIN stop working. **Unhappy:** given I try to remove the last admin, then it's refused | CHT-31 | Must | Agreed |
| US-07 | As a chain admin, I want to set alert limits and delays within caps, so that we avoid false alarms | Given a change, when I save, then it's logged and head office is told. **Unhappy:** given a red limit above 8°C or a delay over 30 minutes, even via the API, then it's refused | CHT-32 | Must | Agreed |
| US-08 | As an inspector, I want time-limited read-only access to named cafés, so that I can check records | Given an invitation, when I sign in before expiry, then I see only those cafés. **Unhappy:** given expiry has passed, then access is refused | CHT-33 | Must | Agreed |
| US-09 | As a café manager, I want a silent or faulty sensor to raise its own alert, so that a broken sensor never looks healthy | Given a sensor misses readings (AS-02), then a sensor-health alert is raised. **Unhappy:** given stuck identical values, then it's flagged | CHT-42 | Must | Agreed (D-08) |
| US-10 | As the sensor partner, I want to pass on signed readings, so that my customers' data arrives | Given a reading signed by a registered sensor, when I send it, then it's stored. **Unhappy:** given a reading for another partner's sensor or a bad signature, then it's rejected | CHT-41 | Must | Agreed |
| US-11 | As a head-office viewer, I want every change and access recorded, so that I can prove what happened | Given any action, then an audit entry is written. **Unhappy:** given the app tries to edit an entry, then it can't | CHT-44 | Must | Agreed |
| US-12 | As café staff, I want to ask the chatbot a food safety question, so that I get an answer from our documents | Given a question, when I ask, then the answer cites its source from my chain or shared guidance. **Unhappy:** given a question about another chain's documents, then nothing from them is returned | CHT-38 | Should | Agreed |
| US-13 | As a ChillTrace Admin, I want to set up a new chain, so that it can start monitoring | Given a second person approves, when I create the chain, then it starts empty and separate. **Unhappy:** given no approval, then it isn't created | CHT-40 | Must | Agreed |
| US-14 | As a chain admin, I want to approve time-limited support access, so that ChillTrace staff only see our data when we agree | Given my approval, when support signs in, then access is limited and expires. **Unhappy:** given no approval, then support sees no customer data | CHT-34 | Must | Agreed |

## Functional requirements (FR-xx)

| ID | Area | Requirement | Personas / stories | Priority | Status |
|---|---|---|---|---|---|
| FR-01 | Readings | Accept readings only from registered, signed sensors via the partner API; keep taken and received times | P-07 / US-10 | Must | Agreed |
| FR-02 | Readings | Flag late, implausible and replayed readings; never store them as normal | P-02 / US-09, US-10 | Must | Agreed |
| FR-03 | Sensor health | Raise an alert for silent, low-battery or stuck sensors | P-02 / US-09 | Must | Agreed (D-08) |
| FR-04 | Alerts | Raise amber (5°C) and red (8°C) alerts after the chain's delay (max 30 minutes) | P-01, P-02 / US-01 | Must | Agreed |
| FR-05 | Alerts | Escalate unacknowledged red alerts to head office after 15 minutes | P-03 / US-01 | Must | Agreed |
| FR-06 | Response | Record acknowledgements and actions with the person, method (passkey or PIN) and server time; PIN marked lower assurance | P-01 / US-02 | Must | Agreed |
| FR-07 | Checks | Record manual checks with server time | P-01 / US-03 | Must | Agreed |
| FR-08 | Repairs | Record repair in progress without hiding red status; schedule reviews | P-02 / US-04 | Must | Agreed |
| FR-09 | Views | Show each role only its own café or chain | P-01 to P-05 / US-05 | Must | Agreed |
| FR-10 | Admin | Chain admins manage own chain's users, sensors and limits within caps; at least two admins | P-04 / US-06, US-07 | Must | Agreed |
| FR-11 | Inspectors | Invite inspectors to named cafés, read-only, with expiry; log every view | P-05 / US-08 | Must | Agreed |
| FR-12 | Platform | ChillTrace Admins set up chains, sensors and partners with two-person approval; no customer data by default | P-06 / US-13, US-14 | Must | Agreed |
| FR-13 | Audit | Write every change and access to an append-only audit log | All / US-11 | Must | Agreed |
| FR-14 | Chatbot | Answer from the user's chain documents and shared guidance only, filtered before search, with sources | P-08 / US-12 | Should | Agreed |
| FR-15 | Alerts out | Send text and email alerts in simulated mode only | P-02 | Must | Agreed |

## Non-functional requirements (NFR-xx)

| ID | Area | Requirement | Target | Test | Priority | Status |
|---|---|---|---|---|---|---|
| NFR-01 | Availability | Alerting and recording available | 99.9% a month | Monthly uptime from an external monitor | Must | Agreed (D-04) |
| NFR-02 | Availability | Dashboard available | 99.5% a month | Same monitor | Must | Agreed (D-04) |
| NFR-03 | Speed of key events | Red alert delivered after its delay ends | Within 60 seconds | Simulated breach, timed end to end | Must | Agreed (D-09) |
| NFR-04 | Data freshness | Dashboard shows latest reading | Within 60 seconds of receipt | Compare received time with display time | Must | Agreed (D-09) |
| NFR-05 | Performance | Dashboard page loads | 95% under 2 seconds | Load test with simulated data | Should | Agreed (D-09) |
| NFR-06 | Scalability | Growth without redesign | 50 chains, 3,000 fridges | Load test at that volume with simulated sensors | Should | Agreed (D-08) |
| NFR-07 | Tenant separation | One chain never reaches another's data, including via the chatbot | Zero cross-chain results | Automated cross-chain tests on every release (user A asks for chain B) | Must | Agreed |
| NFR-08 | Audit | Every change and access logged, tamper-evident | 100% of listed actions | Test each action writes an entry; attempt to edit an entry fails | Must | Agreed |
| NFR-09 | Data residency | Customer data stored in the UK | 100% | Check storage locations in the build config | Must | Agreed (D-07) |
| NFR-10 | Recovery | No lost readings during an outage | 0 lost; sensors buffer 24 hours | Cut the connection for 2 hours with simulated sensors, then count | Must | Agreed (D-05) |
| NFR-11 | Recovery | Database RPO and RTO | RPO 15 minutes, RTO 4 hours | Restore drill from backup, timed | Must | Agreed (D-05) |
| NFR-12 | Retention and deletion | Data kept and deleted on schedule | Periods per data type | Deletion job test on simulated data | Must | Open (AS-05) |
| NFR-13 | Accessibility | Website and portal accessible | WCAG 2.2 AA | Automated checker plus manual keyboard test | Must | Agreed (D-09) |
| NFR-14 | Mobile use | Staff tasks work on a phone | Acknowledge an alert in 3 taps or fewer | Usability test on a small screen | Must | Agreed (D-08) |
| NFR-15 | Time handling | All times stored in UTC, shown in UK local time, correct across clock changes | 0 errors across BST changes | Tests at both clock-change dates | Must | Agreed (D-09) |
| NFR-16 | Browser and device support | Current and previous major versions of the main browsers | 100% of staff tasks | Test matrix | Should | Agreed (D-08) |
| NFR-17 | Observability | Failures noticed before customers report them | Alert to on-call within 5 minutes | Simulated failure | Must | Agreed (D-09) |
| NFR-18 | Cost ceiling | No spend without an approved cost plan | £0 until approved; budget alert set first | Check the budget alert exists before any deploy | Must | Agreed (D-06) |
| NFR-19 | Supportability | Support needs no customer data by default | 0 standing access | Access review | Must | Agreed |
| NFR-20 | Test data | Only simulated data in every environment | 0 real records | Data check before each demo | Must | Agreed |

## Infrastructure needs (INF-xx)

| ID | Need | Driven by |
|---|---|---|
| INF-01 | A device identity service that issues and revokes per-sensor certificates | FR-01, US-10 |
| INF-02 | An ingestion path for streaming readings, with buffering so a slow consumer loses nothing | FR-01, NFR-10 |
| INF-03 | Scheduled jobs for escalation timers, silent-sensor checks and repair reviews | FR-03, FR-05, FR-08 |
| INF-04 | A relational database with chain separation enforced in the database itself | FR-09, NFR-07 |
| INF-05 | Private object storage for documents, separated by chain | FR-14 |
| INF-06 | Append-only audit storage, separate from the app | FR-13, NFR-08 |
| INF-07 | Two identity populations: customers (passkeys, PIN, MFA) and ChillTrace staff (phishing-resistant MFA) | FR-06, FR-12 |
| INF-08 | Two separate front ends: public website and admin portal | FR-09, FR-10, FR-12 |
| INF-09 | A public partner API with per-partner credentials and rate limits | FR-01, US-10 |
| INF-10 | A managed AI service with retrieval filtered before search, and a spend cap | FR-14, NFR-18 |
| INF-11 | A messaging service for alerts, in simulated mode | FR-15 |
| INF-12 | Backups with tested restore; external uptime monitor | NFR-01, NFR-11, NFR-17 |
| INF-13 | Separate environments (dev, staging, production), simulated data in each | NFR-20 |
| INF-14 | A budget alert and spend limit in the cloud account | NFR-18 |

## Out of scope for release one

- Chatbot incident drafting (later; manager confirmation still required when built)
- Inspection PDF upload and chain-admin verification (later)
- Reports and exports (later)
- Real text and email sending (simulated only)
- Shared guidance authoring, until AS-06 is answered
- Any fridge control (never: monitor-only)
- Real customer or personal data (never)

## Hand-over

Next: Enterprise architect (`architect-engineer`) and Secure design (security engineer) review v1. The existing stories CHT-26 to CHT-49 are mapped to keep, change, add or retire only after Secure design signs off.
