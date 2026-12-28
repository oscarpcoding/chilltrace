# ChillTrace: Data inventory (draft v2.1)

> ChillTrace is fictional and every example here is simulated. This is a draft (work item CHT-53). v2 (2026-12-09) adds the data introduced by requirements v3 (CHT-60): AI drafts, part orders, supplier replies and alert delivery records (rows 23 to 26). v2.1 (2026-12-28) corrects the note on products below; no data rows change. v2.2 (2026-12-28, CHT-76) changes wording only.

"Where" names the component from the app design (database, file store, audit log store). The products are in `decisions.md` and on page 2 of the high-level design. Region: AWS eu-west-2 (London).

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
| 18 | Chatbot conversations | question, answer, sources shown | Database or file store (TBC) | The user; Security engineer for review; not other cafés | Confidential | Yes (may contain anything typed) | SR-45, 62 |
| 19 | Reports and exports | CSV or PDF of readings and actions | Generated on request; short-lived link | Same people who can see the data | Confidential | Yes | SR-53 |
| 20 | Alert messages (simulated) | "Fridge 2 at Café A is above 8°C" | Alert service log | On-call person; Security engineer | Internal | No (no personal details in messages) | SR-30 |
| 21 | App and error logs | request IDs, error codes | Log store | Engineers, Security engineer | Internal | Must not contain any | SR-19 |
| 22 | Website content | marketing pages | Website | Anyone | Public | No | - |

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
| Chatbot conversations | Short and set on purpose (SR-62) | Period to set |
| Exports | Link expires; not stored | Expiry to set |
| AI drafts | Unconfirmed after 24 hours: the draft content is deleted; the audit entries (created, expired) are kept. Confirmed drafts become the order or incident record | Decided by the security engineer, 2026-12-09 |
| Part orders and supplier replies | Business record; replies kept with their order | Period to set with the DPO |
| Alert delivery records | Kept with the alert, as evidence | Same period as alerts |

## Open questions

1. Retention periods: who sets them (DPO), and which food safety guidance applies?
2. Where chatbot conversations are stored (row 18).
3. Whether inspection PDFs will contain staff names; if so, they need the personal data rules.
