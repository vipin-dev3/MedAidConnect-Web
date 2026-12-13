# Contributing to MedAidConnect

Thank you for helping improve **MedAidConnect**, an open-source emergency healthcare crowdfunding platform engineered for zero fund diversion.

## Getting Started

1. **Fork and clone** the repository:
   ```bash
   git clone https://github.com/vipin-dev3/MedAidConnect-Web.git
   cd MedAidConnect-Web
   ```
2. **Backend environment:**
   ```bash
   python -m venv venv
   # Windows PowerShell: .\venv\Scripts\Activate.ps1
   # macOS/Linux: source venv/bin/activate
   pip install -r requirements-dev.txt
   cp .env.example .env
   ```
3. **Frontend environment:**
   ```bash
   cd web
   npm ci
   cp .env.example .env.local
   ```
4. **Install pre-commit hooks** (recommended):
   ```bash
   pre-commit install
   pre-commit install --hook-type commit-msg
   ```

## Quality Checks Before Opening a Pull Request

All PRs must pass backend and frontend verification checks:

```bash
# Backend checks
ruff check .
coverage run manage.py test --noinput
coverage report

# Frontend checks (from repository root)
npm --prefix web run lint
npm --prefix web run typecheck
npm --prefix web test
npm --prefix web run build
```

## Commit Message Convention

This repository follows **[Conventional Commits](https://www.conventionalcommits.org/)**:

- `feat:` — New user-facing feature or API endpoint
- `fix:` — Bug fix
- `docs:` — Documentation or README changes
- `test:` — Adding or updating tests
- `refactor:` — Code restructuring with no behavior change
- `ci:` — CI/CD workflow changes
- `chore:` — Tooling, dependencies, or repo maintenance

Example: `fix(donations): validate emergency status before creating Razorpay order`

## Security & Privacy Rules

- Never commit `.env`, API secrets, private keys, or real patient medical documents.
- Do not bypass role-based access control (`accounts/permissions.py`) in API views or frontend routes.
- To report a security vulnerability privately, see [SECURITY.md](SECURITY.md).
