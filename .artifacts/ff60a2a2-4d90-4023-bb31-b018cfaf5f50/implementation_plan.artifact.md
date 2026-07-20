# Implementation Plan - Project Verification

This plan outlines the steps to verify the functional integrity and implementation completeness of the MedAidConnect project, covering both the Django backend and Flutter frontend.

## User Review Required

> [!IMPORTANT]
> Some features (Razorpay, Blockchain, Google Auth) require external API keys and live environments. Verification for these will focus on **code logic**, **error handling**, and **mock/simulated responses**.

## Proposed Changes

### 1. Backend Verification (Django)

We will perform a deep dive into each Django app to ensure models, views, and services are correctly implemented and linked.

#### [accounts](file:///C:/Users/avata/MedAidConnect/accounts)
- Verify `User` model roles (`DONOR`, `HOSPITAL_ADMIN`, `SUPER_ADMIN`, `REVIEW_ADMIN`).
- Verify JWT authentication and `GoogleLoginView`.
- Check `permissions.py` for role-based access control.

#### [hospitals](file:///C:/Users/avata/MedAidConnect/hospitals) & [emergency](file:///C:/Users/avata/MedAidConnect/emergency)
- Verify hospital onboarding flow.
- Verify emergency request state machine (`PENDING` -> `REVIEWING` -> `APPROVED`/`REJECTED`).

#### [ocr](file:///C:/Users/avata/MedAidConnect/ocr) & [documents](file:///C:/Users/avata/MedAidConnect/documents)
- Audit `VerifyDocumentView` logic: Preprocessing, Text Extraction, and Score Calculation.
- Check integration with `EmergencyVerification` model.

#### [donations](file:///C:/Users/avata/MedAidConnect/donations) & [pool](file:///C:/Users/avata/MedAidConnect/pool)
- Verify Razorpay order creation and signature validation.
- Audit the global pool accounting logic in `VerifyPaymentView`.

#### [blockchain](file:///C:/Users/avata/MedAidConnect/blockchain)
- Verify `BlockchainService` for `web3.py` integration and simulation fallbacks.

### 2. Frontend Verification (Flutter)

#### [lib/screens](file:///C:/Users/avata/MedAidConnect/frontend/lib/screens)
- Review screen implementations for each role.
- Verify navigation flow (e.g., Landing -> Login -> Dashboard).

#### [lib/services](file:///C:/Users/avata/MedAidConnect/frontend/lib/services)
- Audit API service classes to ensure they match the Backend REST endpoints.

## Verification Plan

### Automated Tests
- Run existing Django tests: `python manage.py test`.
- Add unit tests for critical paths if missing (e.g., donation allocation).

### Manual Code Audit
- Search for `TODO` or `NotImplementedError` in project source files.
- Verify `TECHNICAL_SPECIFICATION.md` alignment.
