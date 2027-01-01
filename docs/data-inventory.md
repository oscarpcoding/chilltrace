# ChillTrace: Data inventory (v3)

> ChillTrace is fictional and every example here is simulated. First drafted under CHT-53. v3 was signed off by the security engineer on 2027-01-01 (CHT-77), apart from the retention periods that aren't agreed. v2 (2026-12-09) adds the data introduced by requirements v3 (CHT-60): AI drafts, part orders, supplier replies and alert delivery records (rows 23 to 26). v2.1 (2026-12-28) corrects the note on products below; no data rows change. v2.2 (2026-12-28, CHT-76) changes wording only. v3 (2027-01-01) adds the entity catalogue with owner, chain key and retention, rows 27 to 31, and where chatbot conversations are kept.

"Where" names the component from architecture v2 (database, file store, audit log store). The products are in `decisions.md` and on page 1 of the high-level design v2. Region: AWS eu-west-2 (London).

## Classification levels

| Level | Meaning | Example |
|---|---|---|
| Public | Fine for anyone to see | Website marketing pages |
| Internal | ChillTrace staff only; low harm if leaked | App error logs (scrubbed) |
| Confidential | One chain's business data, or personal data; harm if leaked | Readings, alerts, user names |
| Restricted | Leak or change breaks security or evidence | PIN hashes, audit log, credentials |

Every Confidential or Restricted record carries its chain ID and is separated by chain in the database and the file store (SR-20, SR-26).

## Structured data (database unless stated)

| # | Data | Example fields (simulated) | Where | Who needs it | Class | Personal? | SR |
|---|---|---|---|---|---|---|---|
| 1 | Chains and cafés | chain name, café name, café address | Database | All roles in that chain; ChillTrace Admin (set-up only) | Confidential | No | SR-57 |
| 2 | User accounts | name, work email, role, café, status, last login | Database | Chain admin (own chain); the user themself | Confidential | Yes | SR-06, 09, 24 |
| 3 | Sign-in material | passkey public keys, PIN hashes, registered café devices | Database | Sign-in service only; never shown to anyone | Restricted | Yes (linked to a person) | SR-01, 49, 50 |
| 4 | Sensors and fridges | sensor ID, certificate fingerprint, fridge, café, partner. The number of registered sensors sets each café's monthly part-order limit, so only ChillTrace Admins change it | Database | Managers (own café), chain admin, ChillTrace Admin | Confidential | No | SR-12, 14, 65, 72 |
| 5 | Temperature readings | value, taken time, received time, delayed flag, sensor signature | Database | Staff and manager (own café), head office (own chain), inspector (invited cafés) | Confidential (evidence) | No | SR-13, 55 |
| 6 | Alerts, acknowledgements and actions | alert, severity, who acknowledged, action taken, times | Database | Staff and manager (own café), head office, inspector | Confidential (evidence) | Yes (who did it) | SR-04, 29 |
| 7 | Manual checks and repairs | temperature entered, who, server time, repair status | Database | Staff and manager (own café), head office, inspector | Confidential (evidence) | Yes | SR-03, 05 |
| 8 | Alert settings | limits, delays, change history | Database | Chain admin sets; managers and head office view | Confidential | Yes (who changed it) | SR-07 |
| 9 | Inspector invitations | inspector name, email, cafés, expiry | Database | Chain admin; the inspector | Confidential | Yes | SR-08 |
| 10 | Contact details for alerts | on-call name, phone, email | Database | Alert service only; chain admin manages | Confidential | Yes | SR-30 |
| 11 | Support access grants | who, which chain, reason, expiry | Database | Chain admin approves; ChillTrace Admin; Security engineer reviews | Confidential | Yes | SR-31 |
| 12 | Chatbot usage | user, count, cost against cap | Database | AI service; Security engineer | Internal | Yes (user ID) | SR-28 |
| 13 | Audit log | who did what, when, from where | Separate append-only store | Security engineer; chain admin sees own chain's entries | Restricted | Yes | SR-18, 38 |
| 14 | AWS activity log | AWS API calls by people and services | Separate protected log (CloudTrail) | Security engineer only | Restricted | Yes (engineer IDs) | SR-46, 64 |
| 23 | AI drafts (orders and incident reports) | draft content, "drafted by the AI" label, linked sensor or alert, created time, expiry, status, who confirmed and when | Database | Manager (own café) edits and confirms; staff see their own requests | Confidential | Yes (who confirmed) | SR-25, 40, 70, 72 |
| 24 | Part orders | order reference, sensor, item, quantity (fixed choices), café's registered business address, confirmed by, sent time, status | Database | Manager (own café); the order sender service | Confidential | Yes in our record (who confirmed); none in what is sent to the supplier | SR-71, 72, 74 |
| 25 | Supplier replies | status update, received time, accepted or rejected | Database | Manager (own café), shown as plain text; never passed to the chatbot | Confidential (untrusted input from outside ChillTrace) | No | SR-27, 75 |
| 26 | Alert delivery records | channel, result (delivered, failed, retried, sent by the other channel), time, contact reference | Database | Chain admin, on-call contact, Security engineer | Confidential | Yes (contact) | SR-29 |

## Unstructured data (private file store unless stated)

| # | Data | Example | Where | Who needs it | Class | Personal? | SR |
|---|---|---|---|---|---|---|---|
| 15 | Inspection PDFs | inspection report, hash, version, verified status | File store (hash and status in database) | Manager uploads; chain admin verifies; head office, inspector read | Confidential | Likely (names in the report) | SR-21 |
| 16 | Chain food safety documents | the chain's own procedures | File store | That chain's staff; the chatbot, for that chain only | Confidential | Unlikely | SR-26, 27 |
| 17 | Shared guidance | approved general food safety guidance | File store (read-only area) | All chains read; approved people add | Internal | No | SR-22 |
| 18 | Chatbot conversations | question, answer, sources shown | Database (D-56) | The user. Anyone else needs an approved support grant (SR-97) | Confidential | Yes (may contain anything typed) | SR-62, 94, 97 |
| 19 | Reports and exports | CSV or PDF of readings and actions | Generated on request; short-lived link | Same people who can see the data | Confidential | Yes | SR-53 |
| 20 | Alert messages (simulated) | "Fridge 2 at Café A is above 8°C" | Alert service log | On-call person; Security engineer | Internal | No (no personal details in messages) | SR-30 |
| 21 | App and error logs | request IDs, error codes | Log store | Engineers, Security engineer | Internal | Must not contain any | SR-19 |
| 22 | Website content | marketing pages | Website | Anyone | Public | No | - |

## Entity catalogue (v3)

One row for each kind of data. The detail and the security requirements are in the tables above.

- **Owner** is who decides about the data. For a chain's own data that is the chain, and ChillTrace looks after it on the chain's behalf.
- **Chain key** is how the two chains are kept apart. "None" means the data belongs to no chain, and the reason is given.
- **Retention:** "Not agreed" means the period is an open question (AS-05).

| # | Entity | Owner | Class | Chain key | Retention |
|---|---|---|---|---|---|
| 1 | Chains and cafés | ChillTrace Admin | Confidential | Chain ID | Not agreed (SR-57) |
| 2 | User accounts | The chain | Confidential | Chain ID. None for ChillTrace staff | Disabled after 60 days unused. Deletion not agreed |
| 3 | Sign-in material | Security engineer | Restricted | Chain ID. Separate user pool for the portal | Removed with the account |
| 4 | Sensors and fridges | ChillTrace Admin | Confidential | Chain ID, held by ChillTrace and never sent by a sensor | Not agreed |
| 5 | Temperature readings | The chain | Confidential | Chain ID, set after the signature passes | Not agreed |
| 6 | Alerts, acknowledgements and actions | The chain | Confidential | Chain ID | Not agreed |
| 7 | Manual checks and repairs | The chain | Confidential | Chain ID | Not agreed |
| 8 | Alert settings | The chain | Confidential | Chain ID | Not agreed |
| 9 | Inspector invitations | The chain | Confidential | Chain ID | Access ends when the invitation expires. Record not agreed |
| 10 | Contact details for alerts | The chain | Confidential | Chain ID | Removed when the contact is removed |
| 11 | Support access grants | The chain | Confidential | Chain ID | Access ends when the grant expires. Record not agreed |
| 12 | Chatbot usage | Security engineer | Internal | Chain ID | Not agreed |
| 13 | Audit log | Security engineer | Restricted | Chain ID. None when a request is refused before its chain is known | Not agreed. Locked until the period ends |
| 14 | AWS activity log | Security engineer | Restricted | None: it records AWS, not chains | Not agreed. Locked until the period ends |
| 15 | Inspection PDFs | The chain | Confidential | One bucket for each chain | Not agreed |
| 16 | Chain food safety documents | The chain | Confidential | One bucket for each chain | While in use. Old versions not agreed |
| 17 | Shared guidance | ChillTrace Admin | Internal | None: both chains may read it, and it holds no chain data | While in use. Old versions not agreed |
| 18 | Chatbot conversations | The chain | Confidential | Chain ID and person | **Not agreed. 30 days suggested** |
| 19 | Reports and exports | The chain | Confidential | Chain ID, checked when the link is opened | Not stored. Link expiry not agreed |
| 20 | Alert messages (simulated) | Security engineer | Internal | Chain ID | Same as alerts |
| 21 | App and error logs | Security engineer | Internal | None: they must hold no chain data | Not agreed |
| 22 | Website content | Product owner | Public | None: it is public | While in use |
| 23 | AI drafts | The chain | Confidential | Chain ID | Unconfirmed: deleted after 24 hours. Confirmed: kept as the order or incident record |
| 24 | Part orders | The chain | Confidential | Chain ID | Not agreed |
| 25 | Supplier replies | The chain | Confidential | Chain ID, taken from the order | Same as the order |
| 26 | Alert delivery records | The chain | Confidential | Chain ID | Same as alerts |
| 27 | Search index: extracts and their search numbers **(v3, new)** | Whoever owns the document | Same as the document | One index for each chain, one for shared guidance | Removed with the document |
| 28 | Unchecked readings in the intake queue **(v3, new)** | The sensor partner, until checked | Confidential | **None yet.** The chain is unknown until the signature passes (ADR-009) | Until processed, up to the queue's limit. Limit not agreed |
| 29 | Files waiting in quarantine **(v3, new)** | Whoever uploaded the file | Confidential | One area for each chain, one for shared guidance | Until released or refused. Refused files not agreed |
| 30 | Blocked chatbot attempts **(v3, new)** | Security engineer | Restricted | Chain ID | Same as the audit log. Never holds what was typed |
| 31 | Sign-in sessions **(v3, new)** | Security engineer | Restricted | Chain ID | Until sign-out or expiry |

**Live updates add no entity.** An open page asks for new data every 30 seconds, so there is no store of open connections (ADR-010).

## Held elsewhere, never in the database or file store

- **Secrets and keys** (partner API credentials, service keys): a secrets manager only. Never in code, logs, tickets or this inventory. Restricted.
- **Sensor private keys**: stay on the sensor. ChillTrace stores only the certificate fingerprint (row 4).
- **Supplier credentials**: in the secret store; only the order sender can read them (SR-19, SR-73).
- **Card or bank details**: never stored anywhere. ChillTrace doesn't take payment for part orders (SR-73).

## Retention (not decided yet)

| Data | Proposed rule | Status |
|---|---|---|
| Readings, alerts, actions, checks, inspection PDFs | Keep long enough to serve as food safety evidence | Period to verify against official food safety guidance and confirm with the DPO |
| User accounts | Disabled after 60 days unused (SR-09), then deleted after a set period | Period to set with the DPO |
| Audit and AWS logs | Longer than app data, protected from deletion | Period to set |
| Chatbot conversations | Short and set on purpose (SR-62). 30 days suggested | Period to set |
| Exports | Link expires; not stored | Expiry to set |
| AI drafts | Unconfirmed after 24 hours: the draft content is deleted; the audit entries (created, expired) are kept. Confirmed drafts become the order or incident record | Decided by the security engineer, 2026-12-09 |
| Part orders and supplier replies | Business record; replies kept with their order | Period to set with the DPO |
| Alert delivery records | Kept with the alert, as evidence | Same period as alerts |

## Open questions

1. Retention periods: who sets them (DPO), and which food safety guidance applies?
2. Answered 2027-01-01: chatbot conversations are kept in the database (row 18, D-56).
3. Whether inspection PDFs will contain staff names; if so, they need the personal data rules.
