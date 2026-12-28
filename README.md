# MedAidConnect

**Zero-misuse emergency healthcare crowdfunding platform with clinical document verification, direct hospital escrow disbursement, and hybrid Ethereum + IPFS audit trails.**

[![CI](https://github.com/vipin-dev3/MedAidConnect-Web/actions/workflows/ci.yml/badge.svg)](https://github.com/vipin-dev3/MedAidConnect-Web/actions/workflows/ci.yml)
[![Version](https://img.shields.io/github/v/tag/vipin-dev3/MedAidConnect-Web?label=version)](https://github.com/vipin-dev3/MedAidConnect-Web/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-amber.svg)](LICENSE)

---

## What Does It Do?

Medical crowdfunding often suffers from fund diversion, opaque intermediaries, and unverifiable patient claims. **MedAidConnect** eliminates intermediary leakage by routing 100% of verified contributions either to a collective **Medical Emergency Pool** or directly to **verified partner hospital bank accounts**—never personal accounts.

Every emergency request passes through multi-stage validation: hospital onboarding verification, registered physician signature checks, OpenCV + Tesseract OCR document extraction, Pinata IPFS content fingerprinting (CID), and immutable transaction logging on an Ethereum smart contract ([`DonationLedger.sol`](blockchain/contracts/DonationLedger.sol)).

### Live Platform Previews

| Public Landing Portal | Verified Emergency Cases |
| :---: | :---: |
| ![MedAidConnect Landing Page](docs/images/home-landing.png) | ![Verified Emergency Medical Cases](docs/images/emergencies-feed.png) |

| Donor Dashboard (RBAC Protected) | Platform Architecture & Trust Pillars |
| :---: | :---: |
| ![Donor Dashboard](docs/images/donor-dashboard.png) | ![About MedAidConnect](docs/images/about-platform.png) |

---

## Key Features

- **Strict 4-Role RBAC:** Separate portals and backend permission enforcement (`accounts/permissions.py` + `RoleGuard.tsx`) for **Donor**, **Hospital Administrator**, **Review Administrator**, and **Super Administrator**.
- **Direct Hospital Escrow:** Funds flow only to hospitals whose institutional registration and bank accounts are approved by a Super Administrator.
- **MedAid Assistant AI Chatbot:** Role-aware concierge backed by Google Gemini (`gemini-3.5-flash-lite` with automatic model failover and deterministic live-DB fallback when no key is active), Web Speech voice-to-text dictation, and a custom 3D emblem.
- **Clinical Document Verification Pipeline:** Uploaded reports and prescriptions are preprocessed with headless OpenCV, parsed via `pytesseract` OCR, hashed (SHA-256) to block duplicates, matched against registered doctor signatures, and optionally pinned to IPFS when Pinata credentials are provided.
- **Razorpay Order & Signature Verification:** Backend payment order creation and HMAC signature validation (`donations/services.py`) prevent client-side payment spoofing.
- **Hybrid Blockchain Transparency Ledger:** Donations, Emergency Pool allocations, and hospital payouts are recorded on-chain via `web3.py` (with automatic simulation hash fallback when offline).
- **Real-Time WebSocket Alerts:** JWT-authenticated Django Channels (`core/asgi.py`) notify hospitals, donors, reviewers, and super admins live without page reloads.
- **Mobile-First Light & Dark Themes:** Clinical Light theme default paired with an obsidian Dark Mode toggle (`mac_theme`), `44px+` touch targets, skeleton loading states, and zero horizontal overflow from `360px` to `1440px+`.

---

## How Does It Work?

```mermaid
flowchart LR
    subgraph Clients["Clients"]
        Web["Next.js 16 Web App (web/)"]
        Mobile["Flutter Mobile Companion (frontend/)"]
    end

    subgraph Backend["Django 6 + DRF + Channels (core/)"]
        API["REST API & RBAC Permissions"]
        WS["ASGI WebSocket Consumers"]
        OCR["OpenCV + Tesseract OCR Engine"]
        Pay["Razorpay Order & HMAC Verifier"]
    end

    subgraph Storage["Persistence & Integrity"]
        DB["PostgreSQL / SQLite"]
        IPFS["Pinata IPFS (Medical CIDs)"]
        Chain["Ethereum / Ganache (DonationLedger.sol)"]
    end

    Web -->|HTTP + JWT / WS| API
    Web -->|WS + JWT| WS
    Mobile -->|HTTP + JWT| API

    API --> DB
    API --> OCR
    API --> Pay
    OCR --> IPFS
    Pay --> Chain
    API --> WS
```

### Core End-to-End Flow

1. **Hospital Onboarding & Physician Registry:** A Hospital Administrator registers the hospital (`POST /api/register/hospital/`) with license and bank details; a Super Administrator approves it before cases can be filed.
2. **Case Submission & Document Audit:** The Hospital Admin creates an emergency case (`POST /api/emergencies/`) and uploads clinical documents (`POST /api/documents/`), triggering IPFS pinning, OpenCV preprocessing, OCR text extraction, and signature checks.
3. **Independent Clinical Review:** Review Administrators inspect extracted metadata, fraud risk indicators, and medical evidence before approving (`POST /api/emergencies/{id}/approve/`) or rejecting (`POST /api/emergencies/{id}/reject/`) a case.
4. **Verified Funding & On-Chain Audit:** Donors contribute directly to approved cases or to the Emergency Pool via Razorpay checkout. After backend signature verification (`POST /api/verify-payment/`), funds update atomically in the database and the transaction is logged to `DonationLedger.sol`.

---

## How Do I Run It?

### Quick Start (Under 60 Seconds, Local SQLite)

**1. Clone and configure environment files:**

```bash
git clone https://github.com/vipin-dev3/MedAidConnect-Web.git
cd MedAidConnect-Web
cp .env.example .env
cp web/.env.example web/.env.local
```

**2. Start the Django backend (Terminal 1):**

```bash
python -m venv venv
# Windows PowerShell:
.\venv\Scripts\Activate.ps1
# macOS / Linux:
# source venv/bin/activate

pip install -r requirements.txt
python manage.py migrate
python manage.py seed_initial_data
python manage.py runserver 127.0.0.1:8000
```

**3. Start the Next.js web frontend (Terminal 2):**

```bash
cd web
npm ci
npm run dev -- -p 3000
```

Open **[http://localhost:3000](http://localhost:3000)** in your browser and **[http://127.0.0.1:8000/api/docs/](http://127.0.0.1:8000/api/docs/)** for interactive Swagger API documentation.

### Seeded Demo Accounts

Running `python manage.py seed_initial_data` provisions verified test accounts across every role:

| Role | Username | Password | Destination Portal |
| :--- | :--- | :--- | :--- |
| **Donor** | `vipin_donor` | `team@7` | `/dashboard/donor` |
| **Hospital Administrator** | `hospitaladmin` | `team@7` | `/dashboard/hospital` |
| **Review Administrator** | `reviewadmin` | `team@7` | `/dashboard/review` |
| **Super Administrator** | `superadmin` | `team@7` | `/dashboard/admin` & `/admin/` |

> [!NOTE]
> **IPFS / Pinata Status:** Document storage originally integrated **Pinata IPFS** (`PinataIPFSService`) for decentralized CID pinning. The previously connected Pinata account has been deleted; uploads continue working reliably via Django media storage + SHA-256 integrity hashing, and remote IPFS pinning safely skips (`cid = None`) whenever `PINATA_JWT` is unset.

---

### Sample API Usage

Full verified `curl` requests and real server JSON outputs are generated in **[docs/api-examples.md](docs/api-examples.md)**.

**Authenticate (`POST /api/login/`):**

```bash
curl -s -X POST http://127.0.0.1:8000/api/login/ \
  -H "Content-Type: application/json" \
  -d '{"username": "demo_donor", "password": "DemoPassword!2026"}'
```

```json
{
  "refresh": "eyJhbGciOiJIUzI1NiIsInR5...<redacted>",
  "access": "eyJhbGciOiJIUzI1NiIsInR5...<redacted>"
}
```

**Check Global Emergency Pool Status (`GET /api/pool/status/`):**

```bash
curl -s http://127.0.0.1:8000/api/pool/status/
```

```json
{
  "current_balance": "250000.00",
  "total_received": "500000.00",
  "total_disbursed": "250000.00",
  "max_capacity": "2000000.00",
  "fill_percentage": "12.50"
}
```

---

### API & WebSocket Reference

| Module | Endpoint | Methods | Access | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| **Auth** | `/api/register/`, `/api/register/hospital/` | `POST` | Public | Register Donor or Hospital Admin |
| **Auth** | `/api/login/`, `/api/refresh/`, `/api/profile/` | `POST`, `GET`, `PATCH` | Public / Auth | Obtain JWT tokens and manage profile |
| **Hospitals** | `/api/hospitals/`, `/api/hospitals/{id}/approve/` | `GET`, `POST` | Auth / Super Admin | View hospitals & approve/reject onboarding |
| **Doctors** | `/api/doctors/` | `GET`, `POST`, `PATCH` | Hospital Admin | Register physicians and signature images |
| **Emergencies** | `/api/emergencies/`, `/api/emergencies/{id}/approve/` | `GET`, `POST` | Public (Approved) / Review Admin | Create, review, and publish cases |
| **Settlement** | `/api/emergencies/{id}/settle/` | `POST` | Hospital Admin | Submit treatment summary & recovery note |
| **Documents & OCR** | `/api/documents/`, `/api/verify-document/` | `GET`, `POST` | Hospital / Review Admin | Pin to IPFS and run OCR/signature audit |
| **Donations** | `/api/create-order/`, `/api/verify-payment/` | `POST` | Donor | Create Razorpay order and verify payment |
| **Donations** | `/api/donations/my-stats/`, `/api/donations/my-history/` | `GET` | Donor | Personal donation stats and receipts |
| **Emergency Pool** | `/api/pool/status/`, `/api/pool/allocate/` | `GET`, `POST` | Public / Super Admin | View reserve balance & allocate pool funds |
| **Disbursements** | `/api/admin/disburse/`, `/api/transparency/stats/` | `POST`, `GET` | Super Admin / Public | Release funds to hospital bank & audit stats |
| **Blockchain** | `/api/blockchain/logs/`, `/api/blockchain/pool-growth/` | `GET` | Public | Query immutable transaction ledger |
| **Notifications** | `/api/notifications/`, `ws://.../ws/notifications/?token=<JWT>` | `GET`, `POST`, `WS` | Auth / Super Admin | Fetch/broadcast real-time alerts |
| **Feedback** | `/api/feedback/` | `GET`, `POST`, `PATCH` | Auth / Super Admin | Submit support tickets & respond |
| **MedAid Chatbot** | `/api/chatbot/` | `POST` | Public / Role-Scoped | Role-aware Gemini + live DB assistant |

---

### Environment Variable Reference

#### Backend (`.env` — template in [`.env.example`](.env.example))

| Variable | Default / Example | Required | Description |
| :--- | :--- | :--- | :--- |
| `SECRET_KEY` | `replace-with-a-long-random-secret-key` | Production | Django cryptographic signing key |
| `DEBUG` | `True` (`False` in prod) | No | Toggle Django debug mode |
| `ALLOWED_HOSTS` | `localhost,127.0.0.1` | Production | Comma-separated permitted host headers |
| `CORS_ALLOW_ALL_ORIGINS` | `True` | No | Allow all origins in local dev |
| `CORS_ALLOWED_ORIGINS` | `http://localhost:3000` | Production | Allowed CORS origins when `CORS_ALLOW_ALL_ORIGINS=False` |
| `USE_SQLITE` | `True` | No | Force local SQLite (`db.sqlite3`) regardless of Postgres vars |
| `DATABASE_URL` | `postgresql://...` | Production | Full Postgres URL (Render/Neon) |
| `DB_NAME`, `DB_USER`, `DB_PASSWORD`, `DB_HOST`, `DB_PORT` | `medaidconnect` | Optional | Individual PostgreSQL connection settings |
| `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET` | `rzp_test_...` | Payments | Razorpay API credentials for order creation & verification |
| `BLOCKCHAIN_NETWORK`, `BLOCKCHAIN_RPC_URL` | `ganache`, `http://127.0.0.1:7545` | On-chain | Ethereum/Ganache/Polygon RPC endpoint |
| `BLOCKCHAIN_ADMIN_ACCOUNT`, `BLOCKCHAIN_PRIVATE_KEY`, `BLOCKCHAIN_CONTRACT_ADDRESS` | `0x...` | On-chain | Contract & signing wallet (falls back to simulation hashes if unset) |
| `PINATA_API_KEY`, `PINATA_SECRET_API_KEY`, `PINATA_JWT` | — | Optional | Pinata credentials for remote IPFS CID pinning (currently unset after Pinata account deletion; uploads fall back cleanly to local storage + SHA-256 hashing) |
| `GEMINI_API_KEY` *(or `GOOGLE_API_KEY`)*, `GEMINI_MODEL` | `gemini-3.5-flash-lite` | Optional | Google AI Studio key & model for MedAid Assistant (falls back to built-in DB Q&A when unset) |

#### Web Frontend (`web/.env.local` — template in [`web/.env.example`](web/.env.example))

| Variable | Default / Example | Description |
| :--- | :--- | :--- |
| `NEXT_PUBLIC_API_URL` | `http://127.0.0.1:8000/api` | Django backend REST API base URL |
| `NEXT_PUBLIC_RAZORPAY_KEY` | `rzp_test_...` | Publishable Razorpay Key ID (optional if returned by `/api/create-order/`) |

---

### Docker Setup (Optional)

Run the full stack locally with PostgreSQL, Django, and Next.js in one command:

```bash
docker compose up --build
```

- Web UI: `http://localhost:3000`
- Django API & Swagger: `http://localhost:8000/api/docs/`

---

## What Did You Build It With?

| Layer | Technology | Why We Chose It |
| :--- | :--- | :--- |
| **Backend API** | Django 6.0 + Django REST Framework | Mature ORM, atomic DB transactions for financial accounting, and declarative RBAC permissions |
| **Authentication** | `djangorestframework-simplejwt` | Stateless Bearer JWTs shared cleanly across Next.js, Flutter, and WebSocket handshakes |
| **Real-Time** | Django Channels + Daphne | Native ASGI WebSocket rooms per user/role without maintaining a separate Node WebSocket service |
| **Web Frontend** | Next.js 16 + React 19 + TypeScript | App Router static prerendering, strict typing, and fast Vercel deployment |
| **Styling & UI** | Tailwind CSS v4 + Lucide Icons + Framer Motion | Utility-first responsive clinical dashboard layouts with accessible vector iconography |
| **Document Audit** | Headless OpenCV + `pytesseract` + `pdf2image` | Lightweight server-side image preprocessing and OCR extraction without heavy deep-learning runtimes |
| **Blockchain** | Solidity (`DonationLedger.sol`) + `web3.py` | Immutable public ledger for financial events while keeping private PII off-chain in PostgreSQL |
| **AI Chatbot** | Google Gemini (`gemini-3.5-flash-lite`) + Web Speech API | Role-scoped conversational guidance with automatic live-DB fallback and voice-to-text input |
| **Document Storage** | Django Storage + Pinata IPFS *(legacy/optional)* | Stores clinical files with SHA-256 duplicate protection; original Pinata account deleted, so IPFS pinning skips (`cid = None`) unless new `PINATA_JWT` credentials are added |
| **Payments** | Razorpay SDK | Built-in INR order workflow with backend HMAC signature validation |

---

## Folder Structure

```text
MedAidConnect-Web/
├── .github/
│   ├── ISSUE_TEMPLATE/          # Bug report and feature request templates
│   ├── workflows/               # Multi-OS CI matrix & tag-triggered release workflow
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── dependabot.yml           # Automated pip, npm, and GitHub Actions updates
├── accounts/                    # Custom User model, 4-role RBAC permissions, seed command
├── audit/                       # Immutable administrative audit log model
├── blockchain/                  # Solidity contract (DonationLedger.sol), Web3.py & Pinata IPFS
├── chatbot/                     # Role-scoped AI chatbot (Gemini + live DB fallback)
├── core/                        # Django settings, ASGI/WSGI entrypoints, URL routing, root landing
├── documents/                   # Medical document upload ViewSet & IPFS/OCR trigger
├── docs/                        # Reproducible screenshot & API example scripts + assets
├── donations/                   # Razorpay orders, HMAC verification, signals, donor stats
├── emergency/                   # Emergency cases, approval/rejection workflow, treatment settlement
├── feedback/                    # User support tickets & Super Admin responses
├── frontend/                    # Companion Flutter mobile/desktop client
├── funds/                       # Hospital bank payouts & public utilization ledger
├── hospitals/                   # Hospital onboarding, bank accounts, doctor signature registry
├── notifications/               # WebSocket consumers & notification broadcast API
├── ocr/                         # OpenCV preprocessing, OCR parser, signature verification, fraud checks
├── pool/                        # Global Emergency Pool balance & admin fund allocation
├── web/                         # Next.js 16 + TypeScript web application & unit tests
├── .env.example                 # Backend environment variable template
├── CHANGELOG.md                 # Keep a Changelog release history
├── CONTRIBUTING.md              # Contribution workflow & Conventional Commits rules
├── Dockerfile                   # Multi-stage backend container image
├── docker-compose.yml           # Local PostgreSQL + Django + Next.js stack
├── LICENSE                      # MIT License
├── pyproject.toml               # Ruff linter & Coverage.py configuration
├── requirements.txt             # Pinned production Python dependencies
├── requirements-dev.txt         # Testing, coverage, linting, and pip-audit dependencies
└── SECURITY.md                  # Private vulnerability disclosure policy
```

---

## Testing, Linting & Reproducible Demo Assets

All verification runs automatically in [GitHub Actions CI](.github/workflows/ci.yml) on `windows-latest` (Python 3.12/3.13 and Node 20/22).

```bash
# Backend lint, tests, coverage & security audit
ruff check .
coverage run manage.py test --noinput
coverage report
pip-audit -r requirements.txt

# Frontend lint, typecheck, unit tests, build & security audit
npm --prefix web run lint
npm --prefix web run typecheck
npm --prefix web test
npm --prefix web run build
npm --prefix web audit --audit-level=high
```

**Verified Baseline:**
- **Backend (`manage.py test --noinput`):** `41` tests passing (`OK`, Django system check clean).
- **Frontend (`web/`):** ESLint (`0` errors), TypeScript strict (`0` errors), Node unit tests (`8/8` passing), Next.js build (`12/12` routes prerendered).

### Regenerating Demo Assets

```bash
# Regenerate verified API request/response transcripts in docs/api-examples.md
python docs/generate_api_examples.py

# Regenerate real UI screenshots in docs/images/ (requires running backend + web servers)
node docs/capture_screenshots.mjs
```

---

## Roadmap

- [ ] **PostgreSQL + Redis Channel Layer:** Upgrade in-memory Channels layer to `channels-redis` for multi-worker production WebSockets.
- [ ] **Polygon Amoy / Mainnet Verification Links:** Add direct block-explorer URLs when deployed on public EVM testnets/mainnets.
- [ ] **Expanded OCR & Frontend E2E Coverage:** Add image-fixture unit tests for `ocr/preprocessing.py` and Playwright end-to-end RBAC specs in CI.
- [ ] **Tax Receipt PDF Export:** Generate downloadable 80G-compatible donation receipts directly from `/dashboard/donor`.

---

## Contributing & License

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request, and check [CHANGELOG.md](CHANGELOG.md) for release notes.

Distributed under the **MIT License**. See [LICENSE](LICENSE) for full details.
