# ChillTrace architecture v2: traceability

> Fictional company for training purposes. All data is simulated. This is the production design. It isn't running (D-42).

Shows where the design covers each user story, requirement and decision. Part codes are explained in the [component catalogue](2027-01-01_architecture_v2.md#6-component-catalogue). Wording and tests are in [requirements v12](../requirements/2027-01-01_requirements_v12.md), and in Jira under CHT-25 for the security requirements.

**Being listed here means designed, not built or tested.**

| Type | Count | Covered |
|---|---|---|
| User stories | 19 | 19 |
| Functional requirements | 29 | 29 |
| Non-functional requirements | 25 | 25 |
| Infrastructure needs | 25 | 25 |
| Security requirements | 98 | 98 |
| Decisions | 58 | 58 |

## User stories

| ID | Parts | Also in |
|---|---|---|
| US-01 | P5, P7, P1 | Component catalogue |
| US-02 | P1, P4, D1, H5 | Component catalogue |
| US-03 | P1, P4, D1 | Component catalogue |
| US-04 | P1, P4 | Component catalogue |
| US-05 | P1, P4 | Component catalogue |
| US-06 | P1, P4, H5 | Component catalogue |
| US-07 | P1, P4, P5 | Component catalogue |
| US-08 | P2, P4, H5 | Component catalogue |
| US-09 | P5, P7 | Component catalogue |
| US-10 | X1, P3, D4, P4 | Component catalogue |
| US-11 | P4, D3 | Component catalogue |
| US-12 | P4, P6, X3, D6 | Component catalogue |
| US-13 | P2, P4 | Component catalogue |
| US-14 | P1, P2, P4, D3 | Component catalogue |
| US-15 | P4, P6, P8, X5 | Component catalogue |
| US-16 | P4, P6 | Component catalogue |
| US-17 | P2, P4, P9, D2, D6 | Component catalogue |
| US-18 | P4, P5, D1 | Component catalogue |
| US-19 | P1, P4, D1, H6 | Component catalogue |

## Functional requirements

| ID | Parts | Also in |
|---|---|---|
| FR-01 | P3, P4 | ADR-002, ADR-009 |
| FR-02 | P4 | Component catalogue |
| FR-03 | P4, P5 | Component catalogue |
| FR-04 | P4, P5 | Component catalogue |
| FR-05 | P5 | Component catalogue |
| FR-06 | P1, P4 | Component catalogue |
| FR-07 | P1, P4 | Component catalogue |
| FR-08 | P1, P4 | Component catalogue |
| FR-09 | P1, P4 | ADR-010 |
| FR-10 | P1, P4 | Component catalogue |
| FR-11 | P2, P4 | Component catalogue |
| FR-12 | P2, P4 | Component catalogue |
| FR-13 | P4, D3 | Component catalogue |
| FR-14 | P4, P6 | ADR-007, ADR-011 |
| FR-15 | X4, P7 | Component catalogue |
| FR-16 | P4, H5 | Component catalogue |
| FR-17 | P4 | Component catalogue |
| FR-18 | P4, P9 | Architecture v2, ADR-004, ADR-007 |
| FR-19 | X5, P4, P8 | ADR-008, ADR-011 |
| FR-20 | P4 | ADR-008, ADR-011 |
| FR-21 | P4 | ADR-011 |
| FR-22 | P1, P4 | Component catalogue |
| FR-23 | P4, P9 | ADR-007 |
| FR-24 | P4 | Component catalogue |
| FR-25 | P4, P5 | Component catalogue |
| FR-26 | P4, P5 | Component catalogue |
| FR-27 | P4, H6 | Component catalogue |
| FR-28 | P4, P5 | Component catalogue |
| FR-29 | P4, P6 | ADR-008, ADR-011 |

## Non-functional requirements

| ID | Parts | Also in |
|---|---|---|
| NFR-01 | H11 | Component catalogue |
| NFR-02 | H11 | Component catalogue |
| NFR-03 | P5 | ADR-010 |
| NFR-04 | P1 | ADR-010 |
| NFR-05 | P1, P4, H3 | Profiles, ADR-010 |
| NFR-06 | H3 | Profiles, Architecture v2, ADR-002, ADR-009 |
| NFR-07 | D1 | ADR-003 |
| NFR-08 | D3 | Component catalogue |
| NFR-09 | X3 | ADR-006 |
| NFR-10 | D4 | Architecture v2, ADR-002, ADR-009 |
| NFR-11 | D1, H7 | Component catalogue |
| NFR-12 | D1, D2, D3 | Component catalogue |
| NFR-13 | P1 | Component catalogue |
| NFR-14 | P1 | Component catalogue |
| NFR-15 | P4, D1 | Component catalogue |
| NFR-16 | P1 | Component catalogue |
| NFR-17 | H11 | Component catalogue |
| NFR-18 | H10 | Profiles, ADR-001, ADR-006 |
| NFR-19 | P2, P4, H5 | Component catalogue |
| NFR-20 | D1, D2, D3 | Component catalogue |
| NFR-21 | P3, P4, X1 | Component catalogue |
| NFR-22 | H1 | ADR-010 |
| NFR-23 | P7 | Component catalogue |
| NFR-24 | H13 | Profiles, ADR-004 |
| NFR-25 | P3 | Architecture v2, ADR-009 |

## Infrastructure needs

| ID | Parts | Also in |
|---|---|---|
| INF-01 | H6 | Component catalogue |
| INF-02 | D4 | ADR-002, ADR-009 |
| INF-03 | P5 | Component catalogue |
| INF-04 | D1 | ADR-003 |
| INF-05 | D2 | Component catalogue |
| INF-06 | D3, H8 | Component catalogue |
| INF-07 | H5 | ADR-005 |
| INF-08 | P1, P2, H2 | Component catalogue |
| INF-09 | P3, H2 | Component catalogue |
| INF-10 | X3, P6, D6 | ADR-006, ADR-007, ADR-008, ADR-011 |
| INF-11 | P7 | Component catalogue |
| INF-12 | H7, H11 | Component catalogue |
| INF-13 | H13, H15 | Component catalogue |
| INF-14 | H10 | Component catalogue |
| INF-15 | D5 | Component catalogue |
| INF-16 | H10 | Component catalogue |
| INF-17 | H12 | Component catalogue |
| INF-18 | X5, P8 | Component catalogue |
| INF-19 | H1 | Component catalogue |
| INF-20 | H3 | ADR-001 |
| INF-21 | H13 | Component catalogue |
| INF-22 | H12 | Component catalogue |
| INF-23 | H14 | Component catalogue |
| INF-24 | H13 | Component catalogue |
| INF-25 | P9 | ADR-004 |

## Security requirements

| ID | Parts | Also in |
|---|---|---|
| SR-01 | H5 | Data inventory, Architecture v2, ADR-005 |
| SR-02 | H5 | Architecture v2, ADR-005 |
| SR-03 | P4, D1 | Data inventory |
| SR-04 | P4, D1 | Data inventory |
| SR-05 | P4, D1 | Component catalogue |
| SR-06 | P4, D1 | Data inventory, Architecture v2 |
| SR-07 | P4, D1 | Data inventory |
| SR-08 | P2 | Data inventory, Architecture v2 |
| SR-09 | P2, P4, H5 | Data inventory |
| SR-10 | H5 | Component catalogue |
| SR-11 | X1, H6 | Architecture v2 |
| SR-12 | X1 | Data inventory, Architecture v2 |
| SR-13 | P4, D1 | Data inventory, Architecture v2, ADR-009 |
| SR-14 | H6 | Architecture v2 |
| SR-15 | P4, D1 | Architecture v2, ADR-009 |
| SR-16 | P5 | Component catalogue |
| SR-17 | P4 | Architecture v2, ADR-005, ADR-010 |
| SR-18 | D3 | Data inventory, Architecture v2 |
| SR-19 | D5 | Data inventory |
| SR-20 | D1 | Data inventory, Architecture v2, ADR-003 |
| SR-21 | D2 | Data inventory, Architecture v2 |
| SR-22 | P2, P4, P9 | Data inventory, Architecture v2, ADR-004 |
| SR-23 | H2, H7 | Component catalogue |
| SR-24 | D1, D2, D3 | Component catalogue |
| SR-25 | P4 | Data inventory, Architecture v2, ADR-008 |
| SR-26 | P4, D6 | Data inventory, Architecture v2, ADR-007, ADR-011 |
| SR-27 | P6 | Data inventory, Architecture v2, ADR-008, ADR-011 |
| SR-28 | P4, P6, P8 | Data inventory, Architecture v2, ADR-006 |
| SR-29 | P5, P7 | Data inventory, Architecture v2 |
| SR-30 | X4, P7 | Data inventory, Architecture v2 |
| SR-31 | P2, P4, H5 | Data inventory |
| SR-32 | P3, P4, X1 | Component catalogue |
| SR-33 | P1 | Architecture v2 |
| SR-34 | P4 | Architecture v2 |
| SR-35 | P1 | Architecture v2 |
| SR-36 | H12 | Architecture v2 |
| SR-37 | P4 | Architecture v2 |
| SR-38 | H9 | Architecture v2, ADR-005, ADR-008 |
| SR-39 | P4, P6, P8 | Architecture v2 |
| SR-40 | P4, P6, P8 | Component catalogue |
| SR-41 | H3 | Architecture v2 |
| SR-42 | P3, P4 | Architecture v2, ADR-009 |
| SR-43 | D2 | Architecture v2 |
| SR-44 | D1, H4 | Architecture v2 |
| SR-45 | X3 | Architecture v2, ADR-006, ADR-008 |
| SR-46 | H8 | Data inventory |
| SR-47 | H12 | Component catalogue |
| SR-48 | H9 | Component catalogue |
| SR-49 | H5 | Component catalogue |
| SR-50 | P4, D1 | Component catalogue |
| SR-51 | P4, D1 | Component catalogue |
| SR-52 | P4, D1 | Component catalogue |
| SR-53 | P4, D1 | Data inventory |
| SR-54 | H11 | Profiles |
| SR-55 | P4, D1 | Architecture v2 |
| SR-56 | X1 | Architecture v2 |
| SR-57 | P2, P4, H5 | Data inventory |
| SR-58 | H1 | Architecture v2 |
| SR-59 | H12 | Profiles, Architecture v2 |
| SR-60 | H9, H12 | Component catalogue |
| SR-61 | D1, D2, D3 | Component catalogue |
| SR-62 | P4, P6, P8 | Data inventory, Architecture v2, ADR-011 |
| SR-63 | H12 | Architecture v2, ADR-006 |
| SR-64 | H8, H9, H10 | Profiles, Architecture v2 |
| SR-65 | X1, P3 | Architecture v2 |
| SR-66 | P2 | Architecture v2, ADR-005 |
| SR-67 | H12 | Architecture v2 |
| SR-68 | H10 | Architecture v2 |
| SR-69 | H14 | Architecture v2 |
| SR-70 | P4, P6, P8 | Architecture v2, ADR-008 |
| SR-71 | P4, P6, P8 | Data inventory, Architecture v2 |
| SR-72 | P4, P6, P8 | Component catalogue |
| SR-73 | X5, P8 | Data inventory, Architecture v2 |
| SR-74 | X5, P8 | Architecture v2 |
| SR-75 | X5, P8 | Architecture v2 |
| SR-76 | P5 | Component catalogue |
| SR-77 | P5 | Component catalogue |
| SR-78 | P4, D1 | Component catalogue |
| SR-79 | P5, P7 | Architecture v2, ADR-001, ADR-003 |
| SR-80 | P5, D4, H11 | ADR-002, ADR-009 |
| SR-81 | P6 | Architecture v2, ADR-007, ADR-011 |
| SR-82 | P6 | Architecture v2, ADR-006 |
| SR-83 | P8, H4 | Architecture v2 |
| SR-84 | H14 | Architecture v2 |
| SR-85 | H14 | Architecture v2 |
| SR-86 | H14 | Profiles, Architecture v2 |
| SR-87 | H13 | Component catalogue |
| SR-88 | H3 | Component catalogue |
| SR-89 | H13 | Profiles, ADR-001 |
| SR-90 | H15 | Profiles |
| SR-91 | H2 | Profiles |
| SR-92 | X3, P6 | Profiles, Architecture v2, ADR-008, ADR-011 |
| SR-93 | P4 | Architecture v2, ADR-008 |
| SR-94 | P4, P6, P8 | Architecture v2, ADR-008, ADR-011 |
| SR-95 | P9, D2 | Profiles, Architecture v2, ADR-004 |
| SR-96 | D4 | Architecture v2, ADR-009 |
| SR-97 | P4, D1 | Data inventory, Architecture v2, ADR-011 |
| SR-98 | P1 | Architecture v2, ADR-010 |

## Decisions

| ID | Parts | Also in |
|---|---|---|
| D-01 | X1, X2, P6 | This table |
| D-02 | P1, P5, D3 | This table |
| D-03 | P1 to P8 | This table |
| D-04 | H3, H11 | This table |
| D-05 | D1, D4, H7 | This table |
| D-06 | H10 | This table |
| D-07 | See documents | ADR-006 |
| D-08 | P5, H3 | This table |
| D-09 | P1, P4, P5 | This table |
| D-10 | See documents | ADR-007 |
| D-11 | P2, P4 | This table |
| D-12 | Requirements v2 onwards | This table |
| D-13 | P4, D3 | This table |
| D-14 | See documents | ADR-008 |
| D-15 | Section 5, all boundaries | This table |
| D-16 | P4, P7, H1 | This table |
| D-17 | P2, X2 | This table |
| D-18 | See documents | ADR-007 |
| D-19 | P4 | This table |
| D-20 | P5, P4 | This table |
| D-21 | P4, P5, H12 | This table |
| D-22 | See documents | ADR-001, ADR-003, ADR-006 |
| D-23 | H10 | This table |
| D-24 | P4, P5 | This table |
| D-25 | P4 | This table |
| D-26 | P4, P5 | This table |
| D-27 | P4, P5 | This table |
| D-28 | See documents | ADR-002, ADR-003 |
| D-29 | See documents | ADR-006 |
| D-30 | See documents | ADR-007, ADR-011 |
| D-31 | P5, P7, P8, D1 | This table |
| D-32 | D5 | This table |
| D-33 | H11, H12, H14 | This table |
| D-34 | Section 1: v1, superseded | This table |
| D-35 | H12, H13, H14 | This table |
| D-36 | See documents | ADR-005 |
| D-37 | D1, P5, P6. Part changed by D-53 | This table |
| D-38 | See documents | Profiles |
| D-39 | H11, D1, H12 | This table |
| D-40 | See documents | ADR-005 |
| D-41 | See documents | ADR-005 |
| D-42 | See documents | Profiles, Architecture v2, ADR-001 |
| D-43 | See documents | Profiles |
| D-44 | See documents | Profiles |
| D-45 | See documents | Profiles |
| D-46 | See documents | Profiles |
| D-47 | See documents | Architecture v2, ADR-001, ADR-002, ADR-007 |
| D-48 | See documents | Architecture v2, ADR-011 |
| D-49 | See documents | Architecture v2, ADR-008, ADR-011 |
| D-50 | See documents | Profiles, Architecture v2, ADR-008 |
| D-51 | See documents | Profiles, Architecture v2, ADR-004 |
| D-52 | See documents | Profiles, Architecture v2, ADR-004, ADR-007, ADR-008, ADR-011 |
| D-53 | See documents | Architecture v2, ADR-009 |
| D-54 | See documents | Architecture v2, ADR-009 |
| D-55 | See documents | Architecture v2, ADR-010 |
| D-56 | See documents | Data inventory, Architecture v2, ADR-011 |
| D-57 | See documents | Profiles, Architecture v2 |
| D-58 | See documents | ADR-009, ADR-010, ADR-011 |
