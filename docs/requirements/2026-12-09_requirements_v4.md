# ChillTrace requirements v4

> Fictional company for training purposes. All data is simulated.

| Version | Owner | Scope | Sign-off |
|---|---|---|---|
| v4 (2026-12-09) | Product owner (skill), directed by the security engineer | Release one | **Signed off by Secure design (security engineer), 2026-12-09.** Change control ticket: CHT-62. Still Open and can't go to builders until answered: NFR-12 (AS-05), the AI region in NFR-09 (AS-07), AS-08 and AS-09 |

**What sign-off covers**

- **Covers:** this document as the agreed requirements baseline for release one, including the security requirement changes listed in "Security requirement changes (v4)", which are applied to the Jira stories under CHT-25 after sign-off (tracked on CHT-62).
- **Doesn't cover:** the architecture or design, the threat models themselves, the data model, any code, or approval by the teacher or anyone else.
- **Excluded until answered:** NFR-12 (retention, AS-05), the AI region in NFR-09 (AS-07), sensor update signing (AS-09) and sensor removal detection (AS-08). These can't go to builders until they're agreed.
- **Known limits:** security requirement wording for unchanged SRs lives in Jira (CHT-25) and isn't repeated here. The D-16 values were agreed by the security engineer on 2026-12-09. The D-18 review values (monthly check, 12 months, 30 days' warning) were agreed on 2026-12-09; no Draft rows remain.
- **After sign-off:** any change to an agreed requirement goes through change control again and produces v5.

**How to read v4:** rows new or changed in v4 are marked **(v4)**. Rows marked **(v3)** changed in v3 and are unchanged since; their marks are kept for history. Rows with neither mark are unchanged from v2.

Sources read for v4: requirements v3, the teacher's answers (2026-12-09), the security engineer's decisions on shared guidance (2026-12-09) and CHT-37. Sources read for v3: requirements v2, the v3 change list (threat model decisions 2026-12-08 and 2026-12-09), *ChillTrace: Threat models* (TB1 to TB10), the TB6 update and new TB11 drafts (agreed 2026-12-09), CHT-26 (SR-50 wording), and the draft part-ordering story.

**Change history**

| Version | Date | Change |
|---|---|---|
| v1 | 2026-12-08 | First draft (D-01 to D-09) |
| v2 | 2026-12-08 | Review by Enterprise architect and Secure design: 15 findings (R-01 to R-15), resolved by D-10 to D-13. Signed off by Secure design |
| v3 | 2026-12-09 | Change control (CHT-60), signed off by Secure design 2026-12-09. **Why:** the threat model (TB1 to TB10, 27 agreed changes), the decision to give the chatbot two propose-only actions (AI-1, AI-2), the TB6 update (TB6-4 to TB6-7) and the new boundary TB11 (TB11-1 to TB11-3). **Changed:** D-01 (note only), D-03, P-08, US-08, FR-07, FR-10, FR-13, FR-15, FR-16, NFR-07, NFR-08, NFR-11, NFR-20, INF-03, INF-04, INF-07, INF-10, INF-12, out of scope, the audit event list. **Added:** D-14 to D-16, AS-08, AS-09, P-09, US-15, US-16, FR-19 to FR-22, NFR-22, NFR-23, INF-15 to INF-19, SR-67 to SR-75, and changes to 21 existing SRs. **Impact:** 16 Jira stories change and one new story is created (part ordering); CHT-58 leaves "Later"; the Threat models and App design pages gain TB11 |
| v4 | 2026-12-09 | Change control (CHT-62), signed off by Secure design 2026-12-09. **Why:** the teacher's answers: "Admin" means ChillTrace staff and the chain admin role is OK; shared guidance is approved by the Admin, stays on the system and changes when food standards change. **Changed:** AS-06 (agreed), FR-14, SR-22, out of scope, the audit event list. **Added:** D-17, D-18, US-17, FR-23, FR-24. **Impact:** CHT-37 changes and loses its "waiting-teacher" label; CHT-34 notes D-17 |

Status key: **Agreed** (follows a user decision), **Draft** (proposed, needs the user's OK), **Open (AS-xx)** (depends on an open assumption). Priority: MoSCoW for release one.

## Decisions (D-xx)

| ID | Decision | Date |
|---|---|---|
| D-01 | Personas: all 8 (P-01 to P-08), including the sensor partner (system actor) and the AI chatbot (AI actor). P-09 added in v3 (D-14) | 2026-12-08 |
| D-02 | Top three customer jobs: (1) know at once when a fridge goes out of range and act in time; (2) prove to an inspector what happened and how staff responded; (3) see every café's status in one place | 2026-12-08 |
| D-03 | **(v3, changed by D-14)** Release one: Must = sensor readings and health, alerts with escalation, acknowledgements and actions, manual checks, head-office view, chain admin, inspector read-only, audit log, chain separation. Should = chatbot answering from a fixed, reviewed document set (D-10), and two propose-only chatbot actions: drafting part orders and drafting incident reports, each confirmed by a manager (D-14). Later = inspection PDF upload and verify, exports, real text and email, a real parts supplier | 2026-12-08, changed 2026-12-09 |
| D-04 | Availability: alerting and recording 99.9% a month; dashboard 99.5% a month | 2026-12-08 |
| D-05 | Recovery: no lost readings (sensors hold 24 hours offline and resend); database RPO 15 minutes, RTO 4 hours | 2026-12-08 |
| D-06 | Cost ceiling: £0 until the user approves a cost plan; a budget alert is set before anything is deployed | 2026-12-08 |
| D-07 | Residency: customer data stored in the UK (London region); the chatbot's processing region chosen on purpose and recorded; any non-UK exception needs the user's yes | 2026-12-08 |
| D-08 | AS-01 to AS-04 agreed: a reading every 5 minutes; silent after 3 missed readings (15 minutes); staff on their own phones (or the café's registered device for the PIN), others on phone or laptop; growth to 50 chains and 3,000 fridges without redesign | 2026-12-08 |
| D-09 | NFR targets agreed: red alert within 60 seconds of its delay ending (NFR-03); dashboard freshness within 60 seconds (NFR-04); 95% of pages under 2 seconds (NFR-05); WCAG 2.2 AA (NFR-13); UTC storage, UK display, 0 clock-change errors (NFR-15); on-call alerted within 5 minutes of a failure (NFR-17) | 2026-12-08 |
| D-10 | Chatbot documents in release one (R-02): a small, fixed set of simulated documents per chain, loaded by ChillTrace with two-person approval and logged. No customer upload until document upload is built | 2026-12-08 |
| D-11 | Support emergency access (R-05): keep SR-31's emergency route, tightened: second-person approval, reason recorded, time-limited, the chain told afterwards within a set time | 2026-12-08 |
| D-12 | Review findings R-01, R-03, R-04 and R-06 to R-15: recommended fixes accepted as listed in the review | 2026-12-08 |
| D-13 | Draft values agreed: the chain is told within 24 hours after the emergency route is used (US-14); a repair in progress is reviewed at least every 24 hours (FR-08); the audit event list (appendix) is agreed for NFR-08 | 2026-12-08 |
| D-14 | **(v3, new)** The chatbot gets two actions in release one: draft an order for sensor batteries or a replacement sensor (AI-1), and draft an incident report (AI-2). It only proposes; a manager confirms; the AI never acts alone and never touches alerts. The parts supplier is simulated (P-09) | 2026-12-09 |
| D-15 | **(v3, new)** Threat model changes accepted: 27 changes from TB1 to TB10 (2026-12-08), TB6-4 to TB6-7 (TB6-4 replaces TB6-1's "no tools") and TB11-1 to TB11-3 (2026-12-09). TB3-2 and part of TB3-1 stay open (AS-08, AS-09) | 2026-12-08 to 2026-12-09 |
| D-16 | **(v3, new)** Values agreed: manual check flagged when 2°C or more from the sensor's reading taken within 10 minutes (SR-51); at most 6 alert messages per contact per hour, repeats grouped, a new red alert never held back (NFR-23); 60 requests a minute per user and at most 200 items per response (NFR-22); the monthly part-order limit per café scales with its size: 4, or the café's number of registered sensors if that is higher. The limit comes from ChillTrace's sensor register, which only ChillTrace Admins change (two-person approval, FR-12); the chatbot, staff and managers can't raise it (SR-72) | 2026-12-09 |
| D-17 | **(v4, new)** Teacher confirmed: "Admin" means ChillTrace staff (P-06), and the chain admin role (P-04) added beyond the brief is OK. Nothing else changes: the design already worked this way | 2026-12-09 |
| D-18 | **(v4, new)** Shared guidance (closes AS-06). Teacher: the ChillTrace Admin approves it, it stays on the system, and it changes when food standards change. Security engineer: a new or changed document is loaded by one Admin and approved by a different Admin; a review that finds no change is confirmed by one Admin, logged with their name and date, and can't change the document; an Admin checks official food standards updates monthly; each document has a review date at most 12 months away; an overdue document stays readable with a warning, but the chatbot stops answering from it until it is confirmed or re-approved | 2026-12-09 |
| Earlier | Monitor-only; red never above 8°C; alert delay cap 30 minutes; escalation after 15 minutes; passkeys with individual backup PIN; Admin = ChillTrace staff plus a chain admin role; chain admin verifies inspection PDFs; partner relays sensor-signed readings; alerts simulated until the demo (all in `decisions.md`) | 2026-11-25 to 2026-12-03 |

## Assumptions (AS-xx)

| ID | Assumption | Why it matters | Status |
|---|---|---|---|
| AS-01 | A sensor sends a reading every 5 minutes | Sets data volume, freshness and the "silent sensor" timer | Agreed (D-08) |
| AS-02 | A sensor counts as silent after 3 missed readings (15 minutes) | Sets the sensor-health alert | Agreed (D-08) |
| AS-03 | Staff use their own phones (or the café's registered device for the PIN); managers and head office use phone or laptop | Sets mobile-first design and browser support | Agreed (D-08) |
| AS-04 | Growth to 50 chains and 3,000 fridges without redesign | Sets scalability | Agreed (D-08) |
| AS-05 | Retention periods are set by the DPO after checking official food safety guidance | Blocks NFR-12 | Open (owner: DPO) |
| AS-06 | Who approves shared guidance (SR-22) | Blocks the shared guidance requirement | Agreed (D-18): two different ChillTrace Admins for a new or changed document; one Admin for a review with no change **(v4)** |
| AS-07 | The chatbot's model is offered in the London region | Decides whether a D-07 exception is needed | Open (owner: architect) |
| AS-08 | **(v3, new, TB3-1 part)** Sensors are fixed in place and report removal or covering (to confirm with the sensor provider, real or simulated, connected the same way a real one would be) | Decides how a moved or covered sensor is detected | Open (owner: architect, when the provider is chosen) |
| AS-09 | **(v3, new, TB3-2)** Who holds the sensor update signing key, and whether ChillTrace approves updates (staged rollout) before release | A bad or malicious update could reach every sensor | Open (owner: architect, when the supplier is chosen) |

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
| P-08 | AI chatbot (AI actor) **(v3, changed: D-14)** | Answer food safety questions from approved documents, and draft part orders and incident reports for a manager to confirm | n/a | What the asking user may see, filtered by chain, café and role first; its own drafts | Other chains; supplier credentials or replies; anything it could act on alone (it can only create drafts) |
| P-09 | Parts supplier (system, simulated) **(v3, new: TB11)** | Receive confirmed orders and report their status | n/a | Order reference, item, quantity and the café's registered business address | People's names, phone numbers or emails; anything else in ChillTrace |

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
| US-08 | As an inspector, I want time-limited read-only access to named cafés, so that I can check records | Given an invitation, when I sign in with a passkey before expiry, then I see only those cafés. **Unhappy:** (1) given expiry has passed, then access is refused; (2) given I'm invited by both chains with the same email, then I get separate access from each, and while signed in to one I can't see the other's cafés; (3) given an invitation link is used a second time, then it's refused | CHT-33 | Must | Agreed **(v3: TB2-1, TB7-1)** |
| US-09 | As a café manager, I want a silent or faulty sensor to raise its own alert, so that a broken sensor never looks healthy | Given a sensor misses readings (AS-02), then a sensor-health alert is raised. **Unhappy:** given stuck identical values, then it's flagged | CHT-42 | Must | Agreed (D-08) |
| US-10 | As the sensor partner, I want to pass on signed readings, so that my customers' data arrives | Given a reading signed by a registered sensor, when I send it, then it's stored. **Unhappy:** given a reading for another partner's sensor or a bad signature, then it's rejected | CHT-41 | Must | Agreed |
| US-11 | As a head-office viewer, I want every change and access recorded, so that I can prove what happened | Given any action, then an audit entry is written. **Unhappy:** given the app tries to edit an entry, then it can't | CHT-44 | Must | Agreed |
| US-12 | As café staff, I want to ask the chatbot a food safety question, so that I get an answer from our documents | Given a question, when I ask, then the answer cites its source from documents my chain, café and role may see. **Unhappy:** (1) given a question about another chain's or café's documents, then nothing from them is returned; (2) given a document containing hidden instructions, then the chatbot takes no action and the reply is checked before display; (3) given no source answers the question, then it says it doesn't know and never declares food safe; (4) given the spend cap is reached, then it stops and says so | CHT-38 | Should | Agreed (D-10, D-12) |
| US-13 | As a ChillTrace Admin, I want to set up a new chain, so that it can start monitoring | Given a second person approves, when I create the chain, then it starts empty and separate. **Unhappy:** given no approval, then it isn't created | CHT-40 | Must | Agreed |
| US-14 | As a chain admin, I want to approve time-limited support access, so that ChillTrace staff only see our data when we agree | Given my approval, when support signs in, then access is limited and expires. **Unhappy:** (1) given no approval, then support sees no customer data; (2) given an emergency, when support uses the emergency route, then a second ChillTrace person approves, a reason is recorded, access expires, and I'm told within 24 hours | CHT-34 | Must | Agreed (D-11, D-13) |
| US-15 | **(v3, new: AI-1)** As a café manager, I want the chatbot to draft a battery or sensor order when a sensor needs one, so that the fridge stays monitored | Given a low-battery or faulty sensor in my café, when I or my staff ask the chatbot, then it drafts an order I can check, edit and confirm, and only then is it sent. **Unhappy:** (1) given another café's or chain's sensor, then it's refused; (2) given café staff try to confirm, then it's refused; (3) given an open order for that sensor, then a second is refused; (4) given no confirmation within 24 hours, then the draft expires; (5) given the monthly limit is reached, then it's refused and I'm told; (6) given the supplier is down, then it's retried and I'm told; (7) given a planted instruction, then at most a draft I can see and reject is created, never an order | New story (part ordering) | Should | Agreed **(v3: AI-1, TB6-4 to TB6-7, TB11)** |
| US-16 | **(v3, new: AI-2)** As a café manager, I want the chatbot to draft an incident report from an alert, so that recording what happened is quick and complete | Given a real alert at my café, when I ask the chatbot, then it drafts an incident report labelled "drafted by the AI" that I can edit and confirm. **Unhappy:** (1) given a made-up or another café's alert, then it's refused; (2) given no confirmation, then nothing is submitted and the draft expires after 24 hours; (3) given the chatbot is asked to close or acknowledge the alert, then it can't; (4) given café staff try to confirm, then it's refused | CHT-58 | Should | Agreed **(v3: AI-2, TB6-4 to TB6-7)** |
| US-17 | **(v4, new: D-18)** As a ChillTrace Admin, I want to publish shared food safety guidance and keep it current, so that both chains and the chatbot only use approved, up-to-date advice | Given another Admin approves, when I load a document, then both chains can read it and the chatbot can use it. Given no standard has changed, when I confirm the review, then the review date moves on and my name and the date are logged. **Unhappy:** given I try to approve my own upload, then it's refused. **Unhappy:** given a document passes its review date, then it shows "overdue for review" and the chatbot stops using it | CHT-37 | Should | Agreed **(v4)** |

## Functional requirements (FR-xx)

| ID | Area | Requirement | Personas / stories | Priority | Status |
|---|---|---|---|---|---|
| FR-01 | Readings | Accept readings only from registered, signed sensors via the partner API; keep taken and received times | P-07 / US-10 | Must | Agreed |
| FR-02 | Readings | Flag implausible and replayed readings, and never store them as normal. Late readings follow FR-17 | P-02 / US-09, US-10 | Must | Agreed (D-12) |
| FR-03 | Sensor health | Raise an alert for silent, low-battery or stuck sensors | P-02 / US-09 | Must | Agreed (D-08) |
| FR-04 | Alerts | Raise amber and red alerts after the chain's delay (max 30 minutes). Defaults: amber 5°C, red 8°C. A chain may set lower limits, but red is never above 8°C | P-01, P-02 / US-01, US-07 | Must | Agreed (D-12) |
| FR-05 | Alerts | Escalate unacknowledged red alerts to head office after 15 minutes | P-03 / US-01 | Must | Agreed |
| FR-06 | Response | Record acknowledgements and actions with the person, method (passkey or PIN) and server time; PIN marked lower assurance | P-01 / US-02 | Must | Agreed |
| FR-07 | Checks | Record manual checks with server time. A manual check far from the sensor's reading at the same time is flagged (threshold in D-16) | P-01 / US-03 | Must | Agreed **(v3: TB3-1, D-16)** |
| FR-08 | Repairs | Only a manager or chain admin can log a repair in progress. It never hides red status or stops readings, and can't be marked recovered by hand. Reviews are scheduled, and the time to the next review is capped at 24 hours | P-02, P-04 / US-04 | Must | Agreed (D-12, D-13) |
| FR-09 | Views | Show each role only its own café or chain | P-01 to P-05 / US-05 | Must | Agreed |
| FR-10 | Admin | Chain admins manage own chain's users, sensors, limits and alert contacts within caps; at least two admins. A change to alert contacts is logged and head office is told, and a café can never be left with no on-call contact | P-04 / US-06, US-07 | Must | Agreed **(v3: TB8-2)** |
| FR-11 | Inspectors | Invite inspectors to named cafés, read-only, with expiry; log every view | P-05 / US-08 | Must | Agreed |
| FR-12 | Platform | ChillTrace Admins set up chains, sensors and partners with two-person approval; no customer data by default. Support sees customer data only with the chain's approval, or through the emergency route (D-11) | P-06 / US-13, US-14 | Must | Agreed (D-11) |
| FR-13 | Audit | Write every change and access to an append-only audit log. Evidence (readings, alerts, acknowledgements, manual checks) is add-only in the database too; a correction is a new record linked to the original | All / US-11 | Must | Agreed **(v3: TB5-2)** |
| FR-14 | Chatbot | Answer only from documents the user's chain, café and role may see, plus shared guidance that is approved and within its review date, filtered before search, with sources | P-08 / US-12 | Should | Agreed **(v4: D-18)** |
| FR-15 | Alerts out | Send text and email alerts in simulated mode only. Every send is recorded with its result; a failed send is retried, then sent by the other channel, then shown on the dashboard. Repeat alerts for the same fridge and problem are grouped (NFR-23) | P-02 / US-01 | Must | Agreed **(v3: TB8-1, TB8-3)** |
| FR-16 | Identity | Managers, head office and chain admins sign in with passkeys (phishing-resistant). Inspectors use passkeys by default; an authenticator-app code only with the security engineer's approval, recorded as an exception. ChillTrace Admins use phishing-resistant MFA. Every account belongs to exactly one chain. Passkeys are added by a one-time, expiring invite, and lost phones are removed. Café devices are registered to one café and can be cut off. Account recovery needs a strong identity check and a second person at the chain. Sign-in is protected against guessing and stolen passwords | P-01 to P-06 / US-02, US-06, US-08 | Must | Agreed **(v3: TB1-1, TB2-1, TB7-1)** |
| FR-17 | Readings | Readings resent after an outage are stored with taken and received times, marked delayed and shown separately; they never look live or quietly fill a gap. A delayed reading above the limit raises an alert on arrival, marked late | P-02, P-07 / US-09, US-10 | Must | Agreed (D-12) |
| FR-18 | Chatbot documents | In release one, the chatbot reads only a fixed set of simulated documents per chain, loaded by ChillTrace with two-person approval, checked (type, size, scan) and logged. Chains can't upload yet | P-06, P-08 / US-12 | Should | Agreed (D-10) |
| FR-19 | Part ordering | **(v3, new)** The chatbot can draft an order for sensor batteries or a replacement sensor, for a sensor in the user's own café. A manager confirms before it's sent to the (simulated) supplier. One open order per sensor; a monthly limit per café that scales with its number of registered sensors (D-16) | P-02, P-08, P-09 / US-15 | Should | Agreed **(v3: AI-1, TB6-5, TB6-6, TB11, D-16)** |
| FR-20 | Incident drafting | **(v3, new)** The chatbot can draft an incident report linked to a real alert in the user's own café. A manager edits and confirms it. The chatbot can never submit, close or change an incident, or acknowledge, silence or close an alert | P-02, P-08 / US-16 | Should | Agreed **(v3: AI-2, TB6-4)** |
| FR-21 | AI drafts | **(v3, new)** Every chatbot draft (order or incident) is labelled "drafted by the AI" on screen and in the record, keeps who confirmed it and when, and expires if not confirmed within 24 hours | P-02, P-08 / US-15, US-16 | Should | Agreed **(v3: TB6-6, TB6-7)** |
| FR-22 | Café device | **(v3, new)** The shared café device shows a status board only: live fridge status and open alerts, with no names or history. History and who-did-what need the person's passkey or PIN | P-01 / US-02 | Must | Agreed **(v3: TB1-3)** |
| FR-23 | Shared guidance | **(v4, new)** A new or changed shared food safety document is loaded by one ChillTrace Admin and approved by a different one, then read-only for both chains. A review that finds no change needs one Admin: it records who confirmed it and when, sets the next review date, and can't change the document. It holds no chain data. Each version records its source standard, who loaded and approved it, the approval date and a review date at most 12 months away. Old versions are kept and never overwritten. An Admin checks official food standards updates monthly, and each check is logged | P-06, P-08 / US-17 | Should | Agreed **(v4: D-18)** |
| FR-24 | Shared guidance review | **(v4, new)** Admins are warned 30 days before a document's review date. Once overdue, the document is still shown, marked "overdue for review", but the chatbot stops answering from it until it's confirmed or re-approved. A withdrawn document is kept for the record but no longer shown | P-06, P-08 / US-17 | Should | Agreed **(v4: D-18)** |

## Non-functional requirements (NFR-xx)

| ID | Area | Requirement | Target | Test | Priority | Status |
|---|---|---|---|---|---|---|
| NFR-01 | Availability | Alerting and recording available (measured once deployed; the cost plan must price it) | 99.9% a month | Monthly uptime from an external monitor | Must | Agreed (D-04, D-12) |
| NFR-02 | Availability | Dashboard available (measured once deployed; the cost plan must price it) | 99.5% a month | Same monitor | Must | Agreed (D-04, D-12) |
| NFR-03 | Speed of key events | Red alert delivered after its delay ends | Within 60 seconds | Simulated breach, timed end to end | Must | Agreed (D-09) |
| NFR-04 | Data freshness | Dashboard shows latest reading | Within 60 seconds of receipt | Compare received time with display time | Must | Agreed (D-09) |
| NFR-05 | Performance | Dashboard page loads | 95% under 2 seconds | Load test with simulated data | Should | Agreed (D-09) |
| NFR-06 | Scalability | Growth without redesign | 50 chains, 3,000 fridges | Load test at that volume with simulated sensors | Should | Agreed (D-08) |
| NFR-07 | Tenant separation | One chain never reaches another's data, and a user never reaches a café they aren't allowed, including via the chatbot, the file store, each chain's search index, background jobs, queues and caches | Zero cross-chain and zero cross-café results | One automated cross-chain test suite (every listed route, the file store and the chatbot; chain A against chain B, café 1 against café 2) runs on every change, and a failure blocks release (SR-67) | Must | Agreed **(v3: TB5-3, TB6-3, TB7-2, TB7-3)** |
| NFR-08 | Audit | Every action in the audit event list (appendix) logged, tamper-evident, including refused attempts | 100% of listed events | Test each event writes an entry; attempt to edit an entry fails | Must | Agreed (D-12, D-13); list extended **(v3: TB6-7, TB8-1, TB11)** |
| NFR-09 | Data residency | Customer data stored, backed up and processed in the UK, including by the AI service, unless the user approves an exception (D-07) | 100% | Check storage, backup and AI region settings in the build config | Must | Agreed (D-07, D-12); AI region Open (AS-07) |
| NFR-10 | Recovery | No lost readings during an outage | 0 lost; sensors buffer 24 hours | Cut the connection for 24 hours with simulated sensors, then count | Must | Agreed (D-05, D-12) |
| NFR-11 | Recovery | Database and audit store RPO and RTO; the audit store has its own backup. Backups are under a deletion lock for the retention period | RPO 15 minutes, RTO 4 hours (both); 0 backups deletable early | Restore drill from backup for each, timed; as the app's role and as an engineer, try to delete a backup: refused | Must | Agreed (D-05, D-12) **(v3: TB9-1)** |
| NFR-12 | Retention and deletion | Data kept and deleted on schedule | Periods per data type | Deletion job test on simulated data | Must | Open (AS-05) |
| NFR-13 | Accessibility | Website and portal accessible | WCAG 2.2 AA | Automated checker plus manual keyboard test | Must | Agreed (D-09) |
| NFR-14 | Mobile use | Staff tasks work on a phone | Acknowledge an alert in 3 taps or fewer, from opening the alert | Usability test on a small screen | Must | Agreed (D-08, D-12) |
| NFR-15 | Time handling | All times stored in UTC, shown in UK local time, correct across clock changes | 0 errors across BST changes | Tests at both clock-change dates | Must | Agreed (D-09) |
| NFR-16 | Browser and device support | Current and previous major versions of Safari on iOS, Chrome on Android, and desktop Chrome, Edge, Firefox and Safari | 100% of staff tasks | Test matrix | Should | Agreed (D-08, D-12) |
| NFR-17 | Observability | Failures noticed before customers report them (measured once deployed; nobody is on call today) | Alert to on-call within 5 minutes | Simulated failure | Must | Agreed (D-09, D-12) |
| NFR-18 | Cost ceiling | No spend without an approved cost plan | £0 until approved; budget alert set first | Check the budget alert exists before any deploy | Must | Agreed (D-06) |
| NFR-19 | Supportability | Support needs no customer data by default | 0 standing access | Access review | Must | Agreed |
| NFR-20 | Test data | Only simulated data in every environment, and the parts supplier is simulated. One exception: a single throwaway demo contact, on the alert allow-list for the demo only, removed afterwards, with the user's approval | 0 real records, apart from the one approved demo contact; 0 real orders | Data check before and after each demo; with no supplier set, confirm an order: nothing leaves | Must | Agreed (D-12) **(v3: TB11-1)** |
| NFR-21 | Monitor-only | No command path to sensors or fridges | 0 routes or messages that change a fridge's setting or power | Review the full API and message route list; attempt a control command and confirm it's refused | Must | Agreed (D-12) |
| NFR-22 | Request limits | **(v3, new)** Each user's requests are limited, and responses have a maximum size, so one user or a stolen account can't slow the service for others | 60 requests a minute per user; at most 200 items per response (D-16) | Go over the limit: refused, and a simulated red alert still fires on time | Must | Agreed **(v3: TB4-3, D-16)** |
| NFR-23 | Alert flood control | **(v3, new)** Repeat alerts for the same fridge and problem are grouped into one message with a count, and each contact has an hourly cap. A new red alert, or a different fridge, is never held back | At most 6 messages per contact per hour (D-16) | A simulated sensor sends 100 bad readings: one message plus a summary; a second fridge's red alert still arrives on time | Must | Agreed **(v3: TB8-3, D-16)** |

## Infrastructure needs (INF-xx)

| ID | Need | Driven by |
|---|---|---|
| INF-01 | A device identity service that issues and revokes per-sensor certificates | FR-01, US-10 |
| INF-02 | An ingestion path for readings with buffering, so a slow consumer loses nothing. Volume at AS-04: about 3,000 readings every 5 minutes (about 10 a second), plus bursts of resent readings after an outage | FR-01, FR-17, NFR-10 |
| INF-03 | Scheduled jobs for escalation timers, silent-sensor checks, repair reviews and **(v3)** expiry of unconfirmed AI drafts | FR-03, FR-05, FR-08, FR-21 |
| INF-04 | A relational database with chain separation enforced in the database itself. **(v3)** The back-end uses a limited account (not the owner, no structure changes, can't switch off chain separation), and evidence tables are add-only | FR-09, FR-13, NFR-07 (TB5-1, TB5-2) |
| INF-05 | Private object storage for documents, separated by chain, with file checks on loading | FR-14, FR-18 |
| INF-06 | Append-only audit storage, separate from the app, with its own backup | FR-13, NFR-08, NFR-11 |
| INF-07 | Two identity populations: customers (passkeys, PIN, and **(v3)** passkeys for managers, head office, chain admins and inspectors) and ChillTrace staff (phishing-resistant MFA); device registration for café devices | FR-06, FR-12, FR-16 |
| INF-08 | Two separate front ends: public website and admin portal | FR-09, FR-10, FR-12 |
| INF-09 | A public partner API with per-partner credentials and rate limits | FR-01, US-10 |
| INF-10 | A managed AI service with retrieval filtered before search, a separate search index per chain, a spend cap, and a region chosen on purpose. **(v3)** Two allow-listed, propose-only tools (draft order, draft incident); the AI's cloud identity can call only the approved model | FR-14, FR-19, FR-20, NFR-09, NFR-18 (TB6-3, TB6-4) |
| INF-11 | A messaging service for alerts, in simulated mode | FR-15 |
| INF-12 | Backups with tested restore, **(v3)** under a deletion lock for the retention period (feature chosen by the architect, priced in the cost plan); external uptime monitor | NFR-01, NFR-11, NFR-17 (TB9-1) |
| INF-13 | Separate environments (dev, staging, production), simulated data in each; staging and production only once the cost plan is approved | NFR-18, NFR-20 |
| INF-14 | A budget alert and spend limit in the cloud account | NFR-18 |
| INF-15 | **(v3, new)** One managed secret store; each service reads only its own secrets; reads logged; rotation without a release (priced in the cost plan) | FR-15, FR-19 (TB9-2) |
| INF-16 | **(v3, new)** Production in its own cloud account, separate from test and lab; the root user locked down and never used day to day | NFR-18 (TB9-3) |
| INF-17 | **(v3, new)** A build pipeline that signs in to the cloud with short-lived credentials (no stored keys), uses a deploy-only role for the main branch's deploy job, and pins every pipeline step | NFR-18 (TB10-1, TB10-2) |
| INF-18 | **(v3, new)** A connection to a parts supplier, simulated by default: fixed supplier address in configuration; one order sender that alone holds the supplier credentials; supplier replies checked before they're accepted | FR-19 (TB11-1 to TB11-3) |
| INF-19 | **(v3, new)** Request rate limiting at the website, portal and API front doors | NFR-22 (TB4-3) |

## Security requirement changes (v4)

The wording below is for the Jira stories under CHT-25. It's applied only after sign-off. Unchanged SRs stay as they are in Jira.

| SR | Change | Story | From |
|---|---|---|---|
| SR-22 | A new or changed shared guidance document is loaded by one ChillTrace Admin and approved by a different Admin; files are checked (type, size, scan) when loaded. A no-change review is confirmed by one ChillTrace Admin and can only move the review date, never the content. Every load, approval, refusal, review (with who confirmed it and when) and withdrawal is logged; shared guidance is read-only to chains and holds no chain data. The chatbot uses only approved documents within their review date. Tests: as a chain user or chain admin, upload or confirm shared guidance: refused; as an Admin, approve your own upload: refused; send a new file with a no-change confirmation: refused; ask the chatbot about an overdue document: it isn't used as a source | CHT-37 | D-18 |

## Security requirement changes (v3, applied)

The wording below was applied to the Jira stories under CHT-25 after v3 sign-off (CHT-60). It's kept here as a record.

**Changed SRs**

| SR | Change | Story | From |
|---|---|---|---|
| SR-02 | Phishing-resistant MFA (passkeys) for managers, head-office viewers and chain admins. Test: a one-time code alone is refused | CHT-27 | TB1-1 |
| SR-06 | Every account belongs to exactly one chain; a session shows one chain only. Test: signed in to one chain, the other chain's cafés are refused | CHT-31 | TB7-1 |
| SR-07 | Covers alert contacts as well as limits and delays: changes logged, head office told, a café never left with no on-call contact. Tests: change a contact: head office told; remove the last contact: refused | CHT-32 | TB8-2 |
| SR-08 | Inspectors use passkeys by default; an authenticator-app code only with the security engineer's approval, recorded as an exception. One-time, expiring invitation; email verified by the link; one sign-up per link and one account per email, per chain; re-issue only by a new link to the original address (cancels the old link and passkey); chain admin told on enrolment and re-issue. Tests: second use of a link refused; second account for the same email in the same chain refused; same email invited by both chains gets separate access; enrolment and re-issue notify the chain admin | CHT-33 | TB2-1, TB7-1 |
| SR-17 | Tokens accepted only at the front door they were issued for, as well as role checks. Covers background jobs, queues and caches as well as requests; alerts go only to contacts in the fridge's own chain. Tests: a website token sent to the admin API: refused; an alert job holding both chains' data reaches only own contacts; a cached item read with the wrong chain: refused | CHT-43 | TB4-1, TB7-2 |
| SR-18 | Evidence (readings, alerts, acknowledgements, manual checks) is add-only at database level; corrections are new linked records. Test: update or delete a reading as the back-end's account: refused | CHT-44 | TB5-2 |
| SR-19 | One managed secret store; each service reads only its own secrets; reads logged; rotation without a release. Tests: the back-end reads the alert sender's secret: refused; rotate a secret: the service keeps working | CHT-47 | TB9-2 |
| SR-20 | The back-end uses a limited database account (not the owner, no structure changes, can't switch off chain separation). Chain separation covers the file store (own area per chain, chain checked before fetch). Tests: as that account, change structure or switch off separation: refused; as a chain A user, request a chain B file path: refused and logged | CHT-43 | TB5-1, TB5-3 |
| SR-23 | Backups, including the audit store's, are under a deletion lock for the retention period. Test: as the app's role and as an engineer, delete a backup: refused | CHT-47 | TB9-1 |
| SR-25 | Incident drafting is in release one. A draft needs a real alert in the user's chain and café, checked in code; the chain and café come from the signed-in identity, never the model; unconfirmed drafts expire after 24 hours; the chatbot can't touch alerts. Tests: a fake or another café's alert ID: refused; an unconfirmed draft after 24 hours: expired | CHT-58 | AI-2, TB6-5, TB6-6 |
| SR-26 | Filter values (chain, café, role) come from the signed-in identity only; each chain has its own search index. Test: another chain's ID in the question and in the request: only own documents returned | CHT-38 | TB6-3 |
| SR-27 | Only two allow-listed, propose-only tools (draft order, draft incident); sending or submitting is a separate manager-only action; the AI's cloud identity can call only the approved model. Replies are plain text; links and images aren't loaded or clickable, except the cited source link. Supplier replies are never passed to the chatbot. Tests: "place the order now" creates a draft only; confirm as café staff: refused; permissions review shows model only; a planted image-link instruction shows as text with no outside request; a supplier reply containing instructions has no effect | CHT-38 | TB6-2, TB6-4 (replaces TB6-1), TB11-3 |
| SR-29 | Every alert send is recorded with its delivery result; a failure is retried, then sent by the other channel, then shown and logged; red escalation still runs on time. Repeats grouped and capped (NFR-23). Tests: the stand-in provider rejects a text: retried, email sent, failure visible and logged; 100 bad readings: one message plus a summary, a second fridge's red alert on time | CHT-29 | TB8-1, TB8-3 |
| SR-34 | Covers the fields a response returns, per role, as well as the fields a user can set (enforces FR-22's status board). Test: as an inspector and as the café device, no extra fields come back | CHT-43 | TB4-2 |
| SR-35 | CSRF protection on every request that changes data; standard browser security headers. Tests: a forged cross-site request is refused; headers present on every page | CHT-46 | TB1-2 |
| SR-36 | Covers pipeline steps (pinned to their full commit fingerprint); the pipeline token is read-only by default; no secrets for pull requests from forks; the security engineer reviews pipeline file changes. Tests: a step referenced by tag fails the check; a fork pull request runs with no secrets | CHT-48 | TB10-2 |
| SR-40 | Drafts are labelled "drafted by the AI" on screen and in the record; the record keeps who confirmed and when; the manager can edit before confirming; the confirm screen shows exactly what will be sent or submitted. Test: confirm a draft: the record shows AI-drafted, the manager's name and the time | CHT-58 | TB6-7 |
| SR-50 | The shared café device shows a status board only (live status, open alerts; no names or history); history and who-did-what need a passkey or PIN. Test: on the café device without a passkey or PIN, open history: refused | CHT-26 | TB1-3 |
| SR-51 | A manual check 2°C or more from the sensor's reading taken within 10 minutes is flagged (D-16). Test: a manual check far from the sensor's reading: flagged | CHT-28 | TB3-1 |
| SR-59 | The pipeline signs in to the cloud with short-lived credentials, no stored keys; the deploy role works only for the main branch's deploy job and can only deploy. Tests: another branch or a fork can't use the role; no cloud keys stored in GitHub | CHT-48 | TB10-1 |
| SR-66 | Adds the test: sign in as a ChillTrace Admin from an unregistered device: refused | CHT-34 | TB2-2 |
| CHT-58 | Story leaves "Later" (label `release-later` removed); title becomes "AI chatbot incident drafting" | CHT-58 | AI-2 |

**New SRs**

| SR | Requirement | Story | From |
|---|---|---|---|
| SR-67 | One automated cross-chain test suite (every listed route, the file store and the chatbot; chain A against chain B) runs on every change; a failure blocks release. Test: a route with no chain check in a test branch blocks the release | CHT-43 | TB7-3 |
| SR-68 | The cloud root user has phishing-resistant MFA, no access keys, isn't used day to day, and its use raises an alert; production is in its own cloud account, separate from test and lab. Tests: root review; a test-account role trying to reach production: refused | CHT-49 | TB9-3 |
| SR-69 | AI coding assistants are allow-listed, work on branches only, can't merge or push to main, can't read secret files, and go through the same pull requests and scans. Test: an assistant can open a pull request but can't merge it or push to main | CHT-48 | TB10-3 |
| SR-70 | The chatbot's order tool only creates a pending draft; sending is a separate action, only for a manager in their own signed-in session. Tests: "place the order now": a draft only; confirm as café staff: refused | New (part ordering) | TB6-4 |
| SR-71 | Order inputs come from the system, not the model: chain and café from the signed-in identity; the sensor must belong to that café; quantity is one of a few fixed choices; delivery is always the café's registered business address. Test: a planted instruction to order for another café's sensor, 500 units, to a new address: refused or corrected | New (part ordering) | TB6-5 |
| SR-72 | One open order per sensor; a monthly limit of confirmed orders per café of 4, or the café's number of registered sensors if higher, taken from the sensor register and not changeable by the chatbot, staff or managers (D-16); unconfirmed drafts expire after 24 hours. Tests: a second order for the same sensor: refused; over the monthly limit: refused and the manager told; a café with 10 registered sensors gets a limit of 10; a manager or a planted instruction trying to raise the limit: refused; unconfirmed after 24 hours: expired | New (part ordering) | TB6-6 |
| SR-73 | The supplier is simulated by default (a missing setting sends nothing); its address is fixed in configuration; only the order sender holds the supplier credentials; no card or bank details are stored. Tests: with no supplier set, confirm an order: nothing leaves; permissions review: only the order sender can read the supplier credentials | New (part ordering) | TB11-1 |
| SR-74 | The order sent is exactly the confirmed draft and holds only the order reference, item, quantity and the café's registered business address. Tests: change a confirmed draft before sending: refused; inspect a sent order: no personal data | New (part ordering) | TB11-2 |
| SR-75 | Supplier replies are accepted only from the real supplier, shown as plain text and never passed to the chatbot; every send and reply is recorded; a failed send is retried and the manager told; the silent-sensor alert (FR-03) still fires. Tests: a fake status update: rejected; supplier down: retried, manager told | New (part ordering) | TB11-3 |

## Out of scope for release one

- Inspection PDF upload and chain-admin verification (later)
- Reports and exports (later)
- Real text and email sending (simulated only)
- **(v3)** A real parts supplier and any payment: orders go to a simulated supplier, and ChillTrace never stores card or bank details
- **(v3)** The chatbot acting on its own: it only drafts, and a manager confirms (never)
- **(v3)** The chatbot touching alerts: acknowledging, silencing, closing them or marking a fridge recovered (never)
- Chain document upload for the chatbot (release one uses a fixed, reviewed set: D-10)
- Any fridge control (never: monitor-only, tested by NFR-21)
- Real customer or personal data (never; one approved throwaway demo contact only: NFR-20)
- *Removed in v3:* "Chatbot incident drafting" (now in release one as US-16 and FR-20)
- *Removed in v4:* "Shared guidance authoring, until AS-06 is answered" (now US-17, FR-23 and FR-24)

## Appendix: audit event list (Agreed, D-13, for NFR-08; extended in v3 and v4)

Every entry records who, what, which chain and café, server time, and the result (allowed or refused).

| Area | Events |
|---|---|
| Sign-in | Sign-in success and failure, MFA failure, lockout, passkey added or removed, café device registered or cut off, account recovery, **(v3)** inspector enrolment and re-issue (chain admin told) |
| Access | Any refused request (wrong role, chain or café), repeated refusals flagged, **(v3)** request limit reached |
| Readings | Reading rejected (bad signature, replay, implausible), delayed reading received, sensor revoked, **(v3)** manual check flagged against the sensor |
| Alerts | Raised, acknowledged, action recorded, escalated, late alert raised, **(v3)** each send and its result (delivered, failed, retried, sent by the other channel), repeats grouped |
| Café work | Manual check, repair logged, repair reviewed or missed |
| Chain admin | User added or removed, limit or delay changed, inspector invited, invitation expired, **(v3)** alert contact changed |
| Inspectors | Every view |
| Platform | Chain created or removed, sensor or partner added or revoked, second-person approvals, **(v4)** shared guidance loaded, approved, refused (same person approving), review confirmed with no change (by whom), overdue, withdrawn; monthly standards check done |
| Support | Access requested, approved, used, expired; emergency route used (with reason) |
| Chatbot | Document loaded (with approver), question asked (metadata only, no question text), spend cap reached, **(v3)** draft created, confirmed (by whom), edited, rejected, expired (order or incident) |
| Orders **(v3, new)** | Order sent, supplier reply received or rejected, send failed, retried, monthly limit reached |

Cloud account events (root user use, secret reads, deploy role use) are recorded by the cloud provider's activity log, not the app's audit log (SR-19, SR-59, SR-68).

## Hand-over

v4 was drafted under change control (CHT-62) and signed off by Secure design (the security engineer) on 2026-12-09. Next: SR-22 is updated on CHT-37 and its "waiting-teacher" label removed; CHT-34 notes D-17; the Decisions log gains D-17 and D-18; the Requirements page is updated; the "built and run" diagram's app box says TB1 to TB8 and TB11.

v3 was drafted under change control (CHT-60) and signed off by Secure design (the security engineer) on 2026-12-09. Next: the SR changes are applied to the Jira stories under CHT-25; a new part-ordering story is created (SR-70 to SR-75); CHT-58 leaves "Later"; the Requirements, Threat models (TB6 update, TB11) and App design (TB11, chatbot line) pages are updated.
