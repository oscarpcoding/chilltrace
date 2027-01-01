# How to read the requirement IDs

> Fictional company for training purposes. All data is simulated.

This is a reading aid for the requirements documents in this folder. It doesn't change any requirement. The current signed-off baseline is [2027-01-01_requirements_v12.md](2027-01-01_requirements_v12.md) (CHT-77, signed off 2027-01-01).

## ID prefixes

| Prefix | Stands for | What it answers | Example |
|---|---|---|---|
| D-xx | Decision | What did the security engineer decide? | D-16: the agreed limits |
| AS-xx | Assumption | What are we assuming, and is it agreed yet? | AS-07: the AI model is offered in London |
| P-xx | Persona | Who uses (or acts on) the system? | P-02: café manager; P-08: AI chatbot |
| US-xx | User story | What does a person need, and why? Written "As a…, I want…, so that…", with Given/When/Then acceptance criteria and unhappy paths | US-15: chatbot drafts a battery order |
| FR-xx | Functional requirement | What must the system do? | FR-19: part ordering |
| NFR-xx | Non-functional requirement | How well must it do it? Always has a number (target) and a test | NFR-22: 60 requests a minute per user |
| INF-xx | Infrastructure need | What does the build need to make it work? (The need, not the product) | INF-18: simulated supplier connection |
| SR-xx | Security requirement | What must be true so it can't be abused? Each has a requirement, a "must not" and a test. Wording lives in the Jira stories under CHT-25 | SR-70: the chatbot can only create a draft order |
| Mn | Misuse case | How could someone abuse the system? Written "As an attacker I want to…", with its OWASP source and a test QA can run | M1: acknowledge an alert and do nothing |
| Fn | Feature | Which part of the product is it? One Jira epic each | F1: alerts and response |
| TBn | Trust boundary | Where data crosses between things we trust differently | TB11: back-end to parts supplier |
| TBn-x | Threat model finding | A gap found at that boundary, and its fix | TB6-4: tools can only propose |
| R-xx | Review finding | An issue the Enterprise architect or Secure design found in a draft | R-02: chatbot documents |
| AI-n | AI action | An action the chatbot is allowed to propose | AI-1: draft a part order |
| CHT-xx | Jira ticket | Where the work and evidence are tracked | CHT-61: part ordering story |

## Status words

| Status | Meaning |
|---|---|
| Agreed | Follows a decision by the security engineer |
| Draft | Proposed; needs the security engineer's OK |
| Open (AS-xx) | Waits on an open assumption; can't go to builders yet |
| (v3) | New or changed in version 3 |
| (v4) | New or changed in version 4 |
| (v5) | New or changed in version 5 |
| (v6) | New or changed in version 6 |
| (v7) | New or changed in version 7 |
| (v8) | New or changed in version 8 |
| (v9) | New or changed in version 9 |
| (v10) | New or changed in version 10 |
| (v11) | New or changed in version 11 |
| (v12) | New or changed in version 12 |

## Priority (MoSCoW)

| Word | Meaning for release one |
|---|---|
| Must | Release one fails without it |
| Should | Important, but release one could ship without it |
| Could | Nice to have |
| Later / Won't | Not in release one |

## How the IDs link up (traceability)

A threat found at a boundary becomes a security requirement, which protects a user story, which is tracked in a Jira ticket and proven by a test:

TB6-4 (finding), SR-70 (security requirement), US-15 (user story), CHT-61 (Jira story), then the test: "place the order now" creates a draft only.

Following that chain in either direction is how a reviewer checks that every risk has a control, and every control has a test.
