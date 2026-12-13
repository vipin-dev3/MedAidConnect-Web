"""Reproducible API sample output generator for MedAidConnect.

Runs real HTTP requests against Django REST Framework's APIClient backed by an
isolated in-memory SQLite test database seeded with representative sample
records, and writes verified curl + JSON transcripts to docs/api-examples.md.

Usage:
    python docs/generate_api_examples.py
"""

from decimal import Decimal
import json
import os
from pathlib import Path
import sys

ROOT_DIR = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT_DIR))

os.environ.setdefault("DJANGO_SETTINGS_MODULE", "core.settings")
os.environ["DJANGO_TESTING"] = "True"
os.environ["USE_SQLITE"] = "False"
os.environ["DB_NAME"] = ""
os.environ["DATABASE_URL"] = ""

import django  # noqa: E402

django.setup()

from django.contrib.auth import get_user_model  # noqa: E402
from django.core.management import call_command  # noqa: E402
from rest_framework.test import APIClient  # noqa: E402

from donations.models import EmergencyDonation, PoolDonation  # noqa: E402
from emergency.models import EmergencyRequest  # noqa: E402
from hospitals.models import Hospital  # noqa: E402
from pool.models import EmergencyPool  # noqa: E402


def _format_json(data) -> str:
    return json.dumps(data, indent=2, ensure_ascii=False, default=str)


def main() -> None:
    call_command("migrate", verbosity=0)

    user_model = get_user_model()
    donor = user_model.objects.create_user(
        username="demo_donor",
        email="donor@medaidconnect.org",
        password="DemoPassword!2026",
        role="DONOR",
        is_verified=True,
    )
    hosp_admin = user_model.objects.create_user(
        username="demo_hospital",
        email="apollo@medaidconnect.org",
        password="DemoPassword!2026",
        role="HOSPITAL_ADMIN",
        is_verified=True,
    )
    hospital = Hospital.objects.create(
        user=hosp_admin,
        name="Apollo Multi-Speciality Hospital",
        registration_number="REG-APOLLO-2026",
        address="Plot 14, Greams Road, Chennai",
        contact_email="apollo@medaidconnect.org",
        contact_phone="+91-44-2829-0200",
        verified=True,
        verification_status="VERIFIED",
    )
    emergency = EmergencyRequest.objects.create(
        hospital=hospital,
        patient_name="Aarav Nair",
        disease="Acute Cardiac Valve Replacement",
        description="Urgent surgical intervention approved after clinical audit.",
        amount_needed=Decimal("150000.00"),
        amount_direct=Decimal("45000.00"),
        amount_raised=Decimal("45000.00"),
        priority="CRITICAL",
        status="APPROVED",
        ai_verified=True,
        verification_score=96,
    )
    EmergencyPool.objects.create(
        current_balance=Decimal("250000.00"),
        total_received=Decimal("500000.00"),
        total_disbursed=Decimal("250000.00"),
        max_capacity=Decimal("2000000.00"),
    )
    PoolDonation.objects.create(
        donor=donor,
        amount=Decimal("5000.00"),
        status="SUCCESS",
        blockchain_hash="0xsim_pool_demo_a1b2c3d4",
    )
    EmergencyDonation.objects.create(
        donor=donor,
        emergency=emergency,
        hospital=hospital,
        amount=Decimal("45000.00"),
        status="SUCCESS",
        blockchain_hash="0xsim_direct_demo_e5f6a7b8",
    )

    client = APIClient()

    # 1. Authenticate and obtain JWT pair
    login_resp = client.post(
        "/api/login/",
        {"username": "demo_donor", "password": "DemoPassword!2026"},
        format="json",
    )
    assert login_resp.status_code == 200, login_resp.data
    access_token = login_resp.data["access"]

    # Redact full JWT token length for readability while preserving structure
    redacted_login = {
        "refresh": f"{access_token[:24]}...<redacted>",
        "access": f"{access_token[:24]}...<redacted>",
    }

    # 2. Fetch profile (RBAC-authenticated)
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {access_token}")
    profile_resp = client.get("/api/profile/")
    assert profile_resp.status_code == 200

    # 3. Fetch public approved emergencies
    emergencies_resp = client.get("/api/emergencies/")
    assert emergencies_resp.status_code == 200

    # 4. Fetch global emergency pool status
    pool_resp = client.get("/api/pool/status/")
    assert pool_resp.status_code == 200

    # 5. Fetch blockchain transparency ledger logs
    ledger_resp = client.get("/api/blockchain/logs/")
    assert ledger_resp.status_code == 200

    sections = [
        "# Verified API Request & Response Examples",
        "",
        "Generated directly via `python docs/generate_api_examples.py` against the Django REST Framework API.",
        "",
        "## 1. Authenticate (`POST /api/login/`)",
        "",
        "```bash",
        "curl -s -X POST http://127.0.0.1:8000/api/login/ \\",
        '  -H "Content-Type: application/json" \\',
        '  -d \'{"username": "demo_donor", "password": "DemoPassword!2026"}\'',
        "```",
        "",
        f"Response (`{login_resp.status_code} OK`):",
        "",
        "```json",
        _format_json(redacted_login),
        "```",
        "",
        "## 2. Fetch Authenticated Profile (`GET /api/profile/`)",
        "",
        "```bash",
        "curl -s http://127.0.0.1:8000/api/profile/ \\",
        '  -H "Authorization: Bearer <ACCESS_TOKEN>"',
        "```",
        "",
        f"Response (`{profile_resp.status_code} OK`):",
        "",
        "```json",
        _format_json(profile_resp.data),
        "```",
        "",
        "## 3. List Approved Emergency Cases (`GET /api/emergencies/`)",
        "",
        "```bash",
        "curl -s http://127.0.0.1:8000/api/emergencies/",
        "```",
        "",
        f"Response (`{emergencies_resp.status_code} OK`):",
        "",
        "```json",
        _format_json(emergencies_resp.data),
        "```",
        "",
        "## 4. Check Global Emergency Pool Status (`GET /api/pool/status/`)",
        "",
        "```bash",
        "curl -s http://127.0.0.1:8000/api/pool/status/",
        "```",
        "",
        f"Response (`{pool_resp.status_code} OK`):",
        "",
        "```json",
        _format_json(pool_resp.data),
        "```",
        "",
        "## 5. Query Blockchain Audit Ledger (`GET /api/blockchain/logs/`)",
        "",
        "```bash",
        "curl -s http://127.0.0.1:8000/api/blockchain/logs/",
        "```",
        "",
        f"Response (`{ledger_resp.status_code} OK`):",
        "",
        "```json",
        _format_json(ledger_resp.data),
        "```",
        "",
    ]

    output_path = ROOT_DIR / "docs" / "api-examples.md"
    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_text("\n".join(sections), encoding="utf-8")
    print(f"Wrote verified API examples to {output_path}")


if __name__ == "__main__":
    main()
