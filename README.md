# ChillTrace

> **ChillTrace stops a small refrigeration fault turning into a food safety incident,
> ruined stock or a failed inspection.**

ChillTrace is a **fictional** London company that monitors café-chain fridges. Sensors watch
every fridge around the clock, the right person is alerted when something goes wrong, and
ChillTrace keeps trustworthy, time-stamped evidence of what happened and how staff responded.
Each sensor is designed to sign its readings, so a fake or altered one is refused.

It's a portfolio project showing security across the whole SDLC: **designed for production, built
by me, deployed on demand for demonstration**. The production design is for AWS but isn't
running; the [deployment profiles](docs/deployment-profiles.md) explain what runs where. The app is at an early stage: it starts, checks its own health, and is tested and scanned on every pull request.
ChillTrace, its customers and its people are fictional, and all data is fake.

## What's here

| Path | What it is |
|---|---|
| `company.md` | Company facts every AI skill reads first |
| `decisions.md` | Log of important decisions and why |
| `docs/diagrams/` | Level 0 context, Level 1 data flows, App design (TB1 to TB8, TB11), how it's built and run (TB6, TB9, TB10, TB12) and the high-level design. The last two have a page for production and a page for the local profile |
| `docs/deployment-profiles.md` | Production, demo, showcase and local: what changes, what never does |
| `backend/` | The back-end (FastAPI) and its tests |
| `db/` | The database image, its connection rules and the back-end's limited login |
| `front/` | Local only: a small pass-through that stands in for production's load balancers |
| `scripts/` | Local set-up, set-up checks and security scans |
| `.env.example` | Names of the settings the app will need. No values |

## Run it on your machine

This is the local profile. You need Docker. Everything is free, and nothing is reachable from other devices.

```bash
scripts/setup-local.sh                   # creates local passwords and a certificate
docker compose up --build --wait         # starts everything
docker compose run --build --rm tests    # runs the tests
scripts/check-setup.sh                   # checks pinning, rights and open ports
scripts/scan.sh code                     # also: packages, settings, images
```

The health check is at <http://127.0.0.1:8000/health>. Stop everything with `docker compose down`.

## Security

- Secrets are never committed. `.env` files, keys and certificates are ignored by `.gitignore`.
- `main` is protected: changes go through pull requests.
- GitHub secret scanning, push protection and Dependabot alerts are enabled.
- Secrets are also scanned with [gitleaks](https://github.com/gitleaks/gitleaks), locally before each
  commit and in CI on every pull request. After cloning, run once: `pre-commit install`.
- Every pull request, and `main` once a week, is tested and scanned for code flaws (Semgrep) and
  for weak packages, images and settings (Trivy). High or Critical weaknesses with a fix fail the check.
- Packages, images and pipeline steps are pinned to exact fingerprints. New package releases wait
  seven days before use.
- AI coding assistants used on this project follow the guardrails in [`CLAUDE.md`](CLAUDE.md):
  least-privilege, read-only cloud access by default, and human approval before any change.
