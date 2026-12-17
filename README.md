# ChillTrace

> **ChillTrace stops a small refrigeration fault turning into a food safety incident,
> ruined stock or a failed inspection.**

ChillTrace is a **fictional** London company that monitors café-chain fridges. Sensors watch
every fridge around the clock, the right person is alerted when something goes wrong, and
ChillTrace keeps trustworthy, time-stamped evidence of what happened and how staff responded.
Each sensor is designed to prove its identity with its own certificate (AWS IoT Core, planned).

It's a portfolio project showing security across the whole SDLC. **No app code yet.**
ChillTrace, its customers and its people are fictional, and all data is fake.

## What's here

| Path | What it is |
|---|---|
| `company.md` | Company facts every AI skill reads first |
| `decisions.md` | Log of important decisions and why |
| `docs/diagrams/` | Level 0 context, Level 1 data flows, App design (TB1 to TB8, TB11), how it's built and run (TB6, TB9, TB10, TB12) and the two-page high-level design (release one, and the AWS target, not built) |
| `.env.example` | Names of the settings the app will need. No values |

## Security

- Secrets are never committed. `.env` files, keys and certificates are ignored by `.gitignore`.
- `main` is protected: changes go through pull requests.
- GitHub secret scanning, push protection and Dependabot alerts are enabled.
- Secrets are also scanned with [gitleaks](https://github.com/gitleaks/gitleaks), locally before each
  commit and in CI on every pull request. After cloning, run once: `pre-commit install`.
- AI coding assistants used on this project follow the guardrails in [`CLAUDE.md`](CLAUDE.md):
  least-privilege, read-only cloud access by default, and human approval before any change.
