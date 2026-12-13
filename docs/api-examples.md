# Verified API Request & Response Examples

Generated directly via `python docs/generate_api_examples.py` against the Django REST Framework API.

## 1. Authenticate (`POST /api/login/`)

```bash
curl -s -X POST http://127.0.0.1:8000/api/login/ \
  -H "Content-Type: application/json" \
  -d '{"username": "demo_donor", "password": "DemoPassword!2026"}'
```

Response (`200 OK`):

```json
{
  "refresh": "eyJhbGciOiJIUzI1NiIsInR5...<redacted>",
  "access": "eyJhbGciOiJIUzI1NiIsInR5...<redacted>"
}
```

## 2. Fetch Authenticated Profile (`GET /api/profile/`)

```bash
curl -s http://127.0.0.1:8000/api/profile/ \
  -H "Authorization: Bearer <ACCESS_TOKEN>"
```

Response (`200 OK`):

```json
{
  "id": "482e1001-940e-425e-8848-4a0dfc84ff86",
  "username": "demo_donor",
  "email": "donor@medaidconnect.org",
  "phone": null,
  "role": "DONOR",
  "is_verified": true,
  "donated": "₹50,000",
  "status": "Gold",
  "created_at": "2026-12-13T16:05:40.262696Z"
}
```

## 3. List Approved Emergency Cases (`GET /api/emergencies/`)

```bash
curl -s http://127.0.0.1:8000/api/emergencies/
```

Response (`200 OK`):

```json
[
  {
    "id": "098c66c5-93bf-4e79-99f8-187edfc50ab1",
    "documents": [],
    "hospital_name": "Apollo Multi-Speciality Hospital",
    "progress_percentage": "30.00",
    "verification_record": null,
    "created_at": "2026-12-13T16:05:40.866531Z",
    "updated_at": "2026-12-13T16:05:40.866546Z",
    "patient_name": "Aarav Nair",
    "disease": "Acute Cardiac Valve Replacement",
    "description": "Urgent surgical intervention approved after clinical audit.",
    "amount_needed": "150000.00",
    "amount_raised": "45000.00",
    "amount_released": "0.00",
    "amount_direct": "45000.00",
    "amount_pool": "0.00",
    "priority": "CRITICAL",
    "status": "APPROVED",
    "ai_verified": true,
    "verification_score": 96,
    "fraud_score": 0,
    "fraud_level": "LOW",
    "fraud_summary": [],
    "review_required": false,
    "reviewed_at": null,
    "rejection_reason": "",
    "funded_at": null,
    "treatment_summary": "",
    "thank_you_note": "",
    "recovery_image": null,
    "extra_expenses": "0.00",
    "is_settled": false,
    "hospital": "b868a78d-ea52-4d3e-bce7-dda1eb0209bf",
    "reviewed_by": null,
    "doctor": null
  }
]
```

## 4. Check Global Emergency Pool Status (`GET /api/pool/status/`)

```bash
curl -s http://127.0.0.1:8000/api/pool/status/
```

Response (`200 OK`):

```json
{
  "current_balance": "250000.00",
  "total_received": "500000.00",
  "total_disbursed": "250000.00",
  "max_capacity": "2000000.00",
  "fill_percentage": "12.50"
}
```

## 5. Query Blockchain Audit Ledger (`GET /api/blockchain/logs/`)

```bash
curl -s http://127.0.0.1:8000/api/blockchain/logs/
```

Response (`200 OK`):

```json
[
  {
    "type": "POOL_DEPOSIT",
    "donor": "demo_donor",
    "amount": 5000.0,
    "timestamp": 1797177940,
    "tx_hash": "0xsim_pool_demo_a1b2c3d4",
    "status": "IMMUTABLE"
  },
  {
    "type": "EMERGENCY_DONATION",
    "donor": "demo_donor",
    "emergency": "Aarav Nair",
    "hospital": "Apollo Multi-Speciality Hospital",
    "amount": 45000.0,
    "timestamp": 1797177940,
    "tx_hash": "0xsim_direct_demo_e5f6a7b8",
    "status": "IMMUTABLE"
  }
]
```
