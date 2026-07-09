# MedAidConnect: Project Analysis Summary

MedAidConnect is a sophisticated medical crowdfunding platform that leverages AI for verification and Blockchain for transparency.

## 🏗️ Architecture Overview

The project follows a full-stack architecture with a decoupled frontend and backend.

### Backend: Django REST Framework
The backend is built with **Django 6.0.5** and **Django REST Framework**. It's organized into several modular apps:

- **`accounts`**: Custom user model with roles (`DONOR`, `HOSPITAL_ADMIN`, `REVIEW_ADMIN`, `SUPER_ADMIN`). Handles authentication via JWT and Google Auth.
- **`hospitals` & `emergency`**: Core business logic for managing hospital registrations and emergency medical requests.
- **`ocr`**: AI-OCR service using **EasyOCR**, **OpenCV**, and **Pytesseract**. Performs data extraction and fraud detection on medical documents.
- **`donations` & `funds`**: Handles payment processing (Razorpay integration) and fund management.
- **`pool`**: Manages the "Global Emergency Pool" for autonomous fund allocation.
- **`blockchain`**: Integrates with a private Ethereum ledger (Ganache) using **Web3.py** to record immutable transaction logs.
- **`notifications`**: Manages real-time and background notifications for users.

### Frontend: Flutter
The frontend is a **Flutter 3.27** application with a clean, service-oriented structure.

- **`screens/`**: Organized by feature (auth, home, donation, hospital, etc.).
- **`services/`**: Encapsulates API communication, payment integration, and state management for various features.
- **`core/`**: Contains shared themes and utility classes.

## 🔄 Key Workflows

### 1. Document Verification & Fraud Detection
- When a hospital uploads a medical document, the `ocr` app:
    - Generates a SHA256 hash to detect duplicates.
    - Uses `EasyOCR` and `OpenCV` to extract text.
    - Runs a `fraud_engine` to check for mismatches between the text and the form data.
    - Assigns a `verification_score` and `fraud_level`.
    - Automatically approves cases with high confidence or routes them for manual review.

### 2. Autonomous Fund Allocation
- Funds donated by users go into a `Global Emergency Pool`.
- The `pool` service runs an allocation algorithm that:
    - Filters for approved emergencies.
    - Prioritizes them by severity (CRITICAL, HIGH, etc.).
    - Automatically disburses funds from the pool to hospital bank accounts if the balance allows.

### 3. Immutable Transparency
- Every significant financial event (pool deposit, direct donation, pool allocation) is recorded on the blockchain via the `DonationLedger` smart contract.

## 🛠️ Tech Stack Highlights
- **Frameworks**: Django 6.0.5, Flutter 3.27
- **Database**: PostgreSQL (Production), SQLite (Local Dev)
- **AI/OCR**: EasyOCR, OpenCV, Pytesseract
- **Blockchain**: Solidity, Web3.py, Ganache
- **Payments**: Razorpay
- **Auth**: JWT, Google OAuth

---
This analysis confirms a well-structured project with high emphasis on integrity and transparency in the medical crowdfunding space.
