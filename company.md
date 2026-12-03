# ChillTrace

Every skill reads this file first, so the whole team works from the same facts. Fill it in with the Founder skill and keep it up to date.

- **Company:** ChillTrace, a café fridge-monitoring (IoT) company in London (fictional)
- **Mission:** Help café chains keep food safe, with fridge monitoring they can rely on and records they can trust.
- **Customers:** Copper Finch Coffee (10 cafés) and Juniper & Oak Café (15 cafés), whose data must never mix
- **Roles:** café staff, café manager, head-office viewer, chain admin, inspector, ChillTrace Admin
- **Product:** public website with login, separate admin portal, public API for partners (sensor supplier), AI chatbot on AWS Bedrock
- **Data:** structured (temperature readings, alerts, actions) and unstructured (inspection PDFs, food safety documents)
- **Tools:** Jira CHT, Confluence ChillTrace (CHT), draw.io, GitHub oscarpcoding/chilltrace
- **Security framework:** STRIDE, checked against OWASP Top 10:2025, API Security Top 10:2023, LLM Top 10 2026 and the AWS Well-Architected Security Pillar
- **Current phase:** plan

## Company story

ChillTrace monitors every fridge, alerts the right person, and keeps evidence that can be trusted.
Two chains share one platform, but their data and permissions stay completely isolated.
It is monitor-only by design: it reads temperatures but can't control fridges.

The full story (business model, competitors, risk appetite and success metric) is in
Confluence: *ChillTrace: Company story*.
