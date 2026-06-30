# MedAidConnect: Technical Architecture & Workflow Specification

MedAidConnect is a high-integrity, AI-powered medical crowdfunding platform featuring a Hybrid Blockchain ledger, real-time financial transparency, and professional multi-role management consoles.

## 🔄 Core Humanitarian Workflow

### 1. Institutional Intake & Verification
*   **Hospital Onboarding**: Institutions register and upload medical licenses.
*   **Case Creation**: Hospital Admins create emergency requests with mandatory medical reports, doctor signatures, and bills.
*   **AI-OCR Audit (Phase 3/17)**: 
    *   System performs OCR to extract Patient Name, Disease, and Bill Amount.
    *   **Fraud Detection**: Checks for duplicate reports (SHA256 hashing), OCR-form mismatches, and physician verification.
    *   **Autonomous Path**: Genuine cases (>90% confidence, <10% risk) are **Auto-Approved**.
    *   **Manual Path**: High-risk cases are routed to the **Review Dashboard** for Admin inspection.

### 2. Donor Discovery & Engagement
*   **Verified Discovery**: Only `APPROVED` cases are published to the public Home Screen and Search filters.
*   **High-Transparency Detail**: Donors can view AI integrity scores and preview verified medical evidence before contributing.

### 3. Financial Lifecycle (Phase 7/10/14)
*   **Razorpay Integration**: Secure contribution flow with backend signature verification.
*   **The Medical Emergency Pool**: Funds flow from Donor → **Global Pool** (Zero-misuse architecture).
*   **Atomic Accounting**: Every payment triggers an instant update of the individual case's "Raised Amount" and "Progress Bar."

### 4. Hybrid Blockchain Ledger (Phase 15/16)
*   **Immutable Donation Logs**: Every success is written to a Private Ethereum (Ganache) Smart Contract.
*   **Utilization Ledger**: The departure of funds from the Pool to the Hospital Bank is also recorded on-chain, ensuring 100% accountability.

### 5. Emotional ROI & Recovery (Phase 8/9/18)
*   **Live Dashboard Refresh**: Donors see updated stats, badges (Bronze to Platinum), and charts instantly via global refresh listeners.
*   **Treatment Settlement**: Hospitals submit recovery summaries and final bills.
*   **Impact Notifications**: Contributing donors receive: *"Your donation helped save a life ❤️"*

---

## 🛠 Tech Stack
*   **Frontend**: Flutter (3.27 Standard, Premium Gold/White UI).
*   **Backend**: Django REST Framework (PostgreSQL Persistent Storage).
*   **AI/OCR**: Pytesseract + Custom Fraud Risk Engine.
*   **Blockchain**: Web3.py + Solidity (Private Private Ethereum Ledger).
*   **Payments**: Razorpay Flutter SDK + Backend Signature Validation.

---
**MedAidConnect: Pooling Humanity For Emergency Healthcare.** 🚀🏥🛡️⛓️📊
