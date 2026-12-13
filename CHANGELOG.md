# Changelog

All notable changes to **MedAidConnect** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-13

### Added
- **Full-Stack Web Platform (`web/`):** Next.js 16 + React 19 + Tailwind CSS v4 public portal (`/`, `/emergencies`, `/about`, `/contact`) and role-based dashboards (`/dashboard/donor`, `/dashboard/hospital`, `/dashboard/review`, `/dashboard/admin`).
- **Role-Based Access Control (RBAC):** JWT authentication and strict backend permission classes (`IsDonor`, `IsHospitalAdmin`, `IsReviewAdmin`, `IsSuperAdmin`) paired with frontend `RoleGuard` enforcement.
- **Clinical Document Verification & IPFS Storage:** Medical report upload pipeline with Pinata IPFS CID pinning, OpenCV image preprocessing, Tesseract OCR metadata extraction, duplicate SHA-256 detection, and physician signature verification.
- **Hybrid Blockchain Transparency Ledger:** Solidity `DonationLedger.sol` smart contract integrated via `web3.py` with local simulation fallback for recording pool deposits, direct donations, allocations, and payouts.
- **Razorpay Donation Lifecycle & Emergency Pool:** Razorpay order creation, HMAC signature verification, atomic fund accounting, and administrative Emergency Pool allocation/disbursement.
- **Real-Time WebSocket Notifications:** Django Channels + Daphne JWT-authenticated WebSocket notifications across donor, hospital, review, and admin events.
- **Repository & CI Standards:** GitHub Actions CI matrix across Ubuntu, macOS, and Windows (Python 3.12/3.13 + Node 20/22), `ruff` linting, `coverage` reporting, `pip-audit`, `npm audit`, Dependabot, pre-commit hooks, reproducible demo scripts (`docs/`), and Docker setup.

### Fixed
- Read `SECRET_KEY`, `DEBUG`, `ALLOWED_HOSTS`, `CORS_ALLOW_ALL_ORIGINS`, and Razorpay keys from environment variables instead of hardcoded development values.
- Fixed `AdminKPIView` missing model imports (`EmergencyRequest`, `User`) and `AdminFeedbackSerializer` update permissions for Super Administrators.
- Resolved all ESLint and TypeScript strict errors across the Next.js frontend.

[Unreleased]: https://github.com/vipin-dev3/MedAidConnect-Web/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/vipin-dev3/MedAidConnect-Web/releases/tag/v0.1.0
