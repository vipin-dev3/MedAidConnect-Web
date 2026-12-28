from __future__ import annotations

import json
import logging
from decimal import Decimal
from typing import Any

import requests
from django.conf import settings
from django.db.models import Sum

from accounts.models import User
from donations.models import EmergencyDonation, PoolDonation
from emergency.models import EmergencyRequest
from hospitals.models import Doctor, Hospital
from pool.models import EmergencyPool

logger = logging.getLogger(__name__)


def _to_float(value: Decimal | float | int | None) -> float:
    return float(value or 0)


def _format_inr(amount: float) -> str:
    return f"₹{amount:,.0f}"


def build_role_scoped_context(user: User | None) -> dict[str, Any]:
    """Assemble live, role-scoped platform facts without leaking private PII or documents."""
    pool = EmergencyPool.objects.first()
    pool_summary = {
        "current_balance": _to_float(pool.current_balance) if pool else 0.0,
        "total_received": _to_float(pool.total_received) if pool else 0.0,
        "total_disbursed": _to_float(pool.total_disbursed) if pool else 0.0,
        "max_capacity": _to_float(pool.max_capacity) if pool else 2000000.0,
        "fill_percentage": round(float(pool.fill_percentage()), 2) if pool else 0.0,
    }

    approved_qs = (
        EmergencyRequest.objects.select_related("hospital")
        .filter(status=EmergencyRequest.Status.APPROVED)
        .order_by("-created_at")
    )
    approved_cases = [
        {
            "id": str(case.id),
            "patient_name": case.patient_name,
            "disease": case.disease,
            "hospital_name": case.hospital.name,
            "priority": case.priority,
            "amount_needed": _to_float(case.amount_needed),
            "amount_raised": _to_float(case.amount_raised),
        }
        for case in approved_qs[:5]
    ]

    is_authenticated = bool(user and getattr(user, "is_authenticated", False))
    role = getattr(user, "role", "PUBLIC") if is_authenticated else "PUBLIC"

    context: dict[str, Any] = {
        "role": role,
        "authenticated": is_authenticated,
        "username": user.username if is_authenticated else None,
        "pool": pool_summary,
        "approved_emergencies_count": approved_qs.count(),
        "featured_emergencies": approved_cases,
        "role_metrics": {},
    }

    if not is_authenticated or user is None:
        return context

    if role == User.Role.DONOR:
        direct_total = (
            EmergencyDonation.objects.filter(donor=user, status="SUCCESS")
            .aggregate(total=Sum("amount"))["total"]
        )
        pool_total = (
            PoolDonation.objects.filter(donor=user, status="SUCCESS")
            .aggregate(total=Sum("amount"))["total"]
        )
        direct_count = EmergencyDonation.objects.filter(donor=user, status="SUCCESS").count()
        pool_count = PoolDonation.objects.filter(donor=user, status="SUCCESS").count()
        context["role_metrics"] = {
            "total_donated": _to_float(direct_total) + _to_float(pool_total),
            "direct_donations_count": direct_count,
            "pool_donations_count": pool_count,
        }
    elif role == User.Role.HOSPITAL_ADMIN:
        hospital = Hospital.objects.filter(user=user).first()
        if hospital:
            hosp_cases = EmergencyRequest.objects.filter(hospital=hospital)
            context["role_metrics"] = {
                "hospital_name": hospital.name,
                "hospital_verified": hospital.verified,
                "doctors_count": Doctor.objects.filter(hospital=hospital).count(),
                "total_cases": hosp_cases.count(),
                "pending_cases": hosp_cases.filter(
                    status__in=[
                        EmergencyRequest.Status.DRAFT,
                        EmergencyRequest.Status.PENDING,
                        EmergencyRequest.Status.OCR_PROCESSING,
                        EmergencyRequest.Status.UNDER_REVIEW,
                    ]
                ).count(),
                "approved_cases": hosp_cases.filter(
                    status=EmergencyRequest.Status.APPROVED
                ).count(),
            }
    elif role == User.Role.REVIEW_ADMIN:
        context["role_metrics"] = {
            "pending_review_count": EmergencyRequest.objects.filter(
                status__in=[
                    EmergencyRequest.Status.PENDING,
                    EmergencyRequest.Status.UNDER_REVIEW,
                ]
            ).count(),
            "approved_or_funded_count": EmergencyRequest.objects.filter(
                status__in=[
                    EmergencyRequest.Status.APPROVED,
                    EmergencyRequest.Status.FUNDED,
                ]
            ).count(),
            "rejected_count": EmergencyRequest.objects.filter(
                status=EmergencyRequest.Status.REJECTED
            ).count(),
        }
    elif role == User.Role.SUPER_ADMIN:
        context["role_metrics"] = {
            "total_users": User.objects.count(),
            "total_hospitals": Hospital.objects.count(),
            "pending_hospitals": Hospital.objects.filter(verified=False).count(),
            "pending_cases": EmergencyRequest.objects.filter(
                status__in=[
                    EmergencyRequest.Status.PENDING,
                    EmergencyRequest.Status.UNDER_REVIEW,
                ]
            ).count(),
        }

    return context


def build_system_prompt(context: dict[str, Any]) -> str:
    return (
        "You are MedAid Assistant, the helpful concierge for MedAidConnect, a zero-misuse "
        "emergency healthcare crowdfunding platform.\n"
        "Core facts about MedAidConnect:\n"
        "- Donations go strictly into verified partner hospital bank accounts or the collective "
        "Emergency Medical Pool—never to personal bank accounts.\n"
        "- Verification checks hospital licenses, registered physician signatures, OCR extraction "
        "on clinical documents, IPFS content identifiers (CIDs), and Review Admin approval.\n"
        "- Payments use Razorpay with backend HMAC verification and immutable Ethereum ledger logging.\n"
        "- Roles are DONOR, HOSPITAL_ADMIN, REVIEW_ADMIN, and SUPER_ADMIN.\n\n"
        "Strict guardrails:\n"
        "1. Rely ONLY on the live JSON platform context below for numbers, cases, and account metrics. "
        "Never invent patients, amounts, or URLs.\n"
        "2. Do NOT provide medical diagnoses, clinical prescriptions, or treatment advice. Advise users "
        "to consult licensed physicians for medical decisions.\n"
        "3. Never reveal private medical documents, unapproved case details to public users, or other users' data.\n"
        "4. Keep answers concise (2-5 sentences or brief bullet points) and friendly.\n\n"
        f"Live role-scoped context:\n{json.dumps(context, ensure_ascii=False)}"
    )


DEFAULT_GEMINI_MODEL = "gemini-3.5-flash-lite"
FALLBACK_GEMINI_MODELS = ("gemini-3.5-flash-lite", "gemini-flash-lite-latest")


def call_gemini(
    message: str,
    history: list[dict[str, str]],
    context: dict[str, Any],
) -> str | None:
    api_key = getattr(settings, "GEMINI_API_KEY", "").strip()
    if not api_key:
        return None

    configured = (
        getattr(settings, "GEMINI_MODEL", DEFAULT_GEMINI_MODEL).strip()
        or DEFAULT_GEMINI_MODEL
    )
    if configured.startswith("models/"):
        configured = configured[len("models/") :]

    candidates_models: list[str] = []
    for candidate in (configured, *FALLBACK_GEMINI_MODELS):
        if candidate and candidate not in candidates_models:
            candidates_models.append(candidate)

    contents = [
        {
            "role": "model" if turn["role"] == "assistant" else "user",
            "parts": [{"text": turn["content"]}],
        }
        for turn in history
        if turn.get("content")
    ]
    contents.append({"role": "user", "parts": [{"text": message}]})

    payload = {
        "systemInstruction": {
            "parts": [{"text": build_system_prompt(context)}],
        },
        "contents": contents,
        "generationConfig": {
            "temperature": 0.3,
            "maxOutputTokens": 450,
        },
    }

    for model in candidates_models:
        endpoint = f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"
        try:
            response = requests.post(
                endpoint,
                headers={
                    "Content-Type": "application/json",
                    "x-goog-api-key": api_key,
                },
                json=payload,
                timeout=12,
            )
            if response.status_code in (404, 503):
                logger.warning("Gemini model %s returned %s, trying fallback", model, response.status_code)
                continue
            if response.status_code != 200:
                logger.warning("Gemini API returned status %s", response.status_code)
                return None

            data = response.json()
            candidates = data.get("candidates") or []
            if not candidates:
                return None
            parts = candidates[0].get("content", {}).get("parts") or []
            text = "".join(
                p.get("text", "") for p in parts if not p.get("thought")
            ).strip()
            if text:
                return text
        except Exception as exc:
            logger.warning("Gemini request failed cleanly, falling back: %s", exc)
            return None

    return None


def suggest_actions(message: str, context: dict[str, Any]) -> list[dict[str, str]]:
    text = message.lower()
    role = context.get("role", "PUBLIC")
    actions: list[dict[str, str]] = []

    if any(k in text for k in ("pool", "reserve", "fund")):
        actions.append({"label": "View Medical Pool", "href": "/#pool"})
    if any(k in text for k in ("case", "emergenc", "patient", "donate", "help", "support")):
        actions.append({"label": "Active Emergencies", "href": "/emergencies"})
    if any(k in text for k in ("escrow", "blockchain", "ipfs", "verify", "trust", "how")):
        actions.append({"label": "About & Verification", "href": "/about"})

    if role == User.Role.DONOR:
        actions.append({"label": "My Donor Dashboard", "href": "/dashboard/donor"})
    elif role == User.Role.HOSPITAL_ADMIN:
        actions.append({"label": "Hospital Console", "href": "/dashboard/hospital"})
    elif role == User.Role.REVIEW_ADMIN:
        actions.append({"label": "Review Queue", "href": "/dashboard/review"})
    elif role == User.Role.SUPER_ADMIN:
        actions.append({"label": "Admin Governance", "href": "/dashboard/admin"})

    if not actions:
        actions = [
            {"label": "Browse Emergencies", "href": "/emergencies"},
            {"label": "Medical Pool", "href": "/#pool"},
        ]

    # Deduplicate by href while preserving order (max 3 chips)
    seen: set[str] = set()
    unique: list[dict[str, str]] = []
    for action in actions:
        if action["href"] not in seen:
            seen.add(action["href"])
            unique.append(action)
    return unique[:3]


def suggest_prompts(context: dict[str, Any]) -> list[str]:
    role = context.get("role", "PUBLIC")
    if role == User.Role.HOSPITAL_ADMIN:
        return [
            "What is my hospital status?",
            "How does case verification work?",
            "Emergency Pool balance",
        ]
    if role == User.Role.REVIEW_ADMIN:
        return [
            "How many cases await review?",
            "How do I verify an emergency?",
            "Active approved cases",
        ]
    if role == User.Role.SUPER_ADMIN:
        return [
            "Platform status summary",
            "Pending hospital approvals",
            "Emergency Pool balance",
        ]
    if role == User.Role.DONOR:
        return [
            "Show my donation summary",
            "Urgent emergencies right now",
            "How does hospital escrow work?",
        ]
    return [
        "Show urgent cases",
        "Emergency Pool balance",
        "How does zero-misuse escrow work?",
    ]


def generate_deterministic_reply(message: str, context: dict[str, Any]) -> str:
    text = message.lower().strip()
    role = context.get("role", "PUBLIC")
    pool = context["pool"]
    cases = context["featured_emergencies"]
    metrics = context.get("role_metrics", {})

    if any(k in text for k in ("diagnos", "symptom", "medicine", "dosage", "prescribe")):
        return (
            "I cannot provide medical diagnoses, prescriptions, or treatment advice. "
            "Please consult a licensed doctor or contact a partner hospital directly for clinical care. "
            "I can still help you explore verified emergency fundraising cases or check how hospital escrow works."
        )

    if any(k in text for k in ("my donation", "donated", "my impact", "receipt")) and role == User.Role.DONOR:
        return (
            f"You have contributed {_format_inr(metrics.get('total_donated', 0))} across "
            f"{metrics.get('direct_donations_count', 0)} emergency case donation(s) and "
            f"{metrics.get('pool_donations_count', 0)} Emergency Pool contribution(s). "
            "You can inspect transaction hashes and payment statuses anytime in My Donations."
        )

    if role == User.Role.HOSPITAL_ADMIN and any(k in text for k in ("my hospital", "doctor", "pending", "status", "settlement")):
        if not metrics:
            return "Your account is marked as Hospital Administrator, and no hospital record is linked yet."
        verified_label = "Verified Partner Hospital" if metrics.get("hospital_verified") else "Pending Super Admin Verification"
        return (
            f"{metrics['hospital_name']} is currently {verified_label}. "
            f"You have {metrics['doctors_count']} registered doctor(s), "
            f"{metrics['pending_cases']} case(s) in draft/pending review, and "
            f"{metrics['approved_cases']} approved live case(s)."
        )

    if role == User.Role.REVIEW_ADMIN and any(k in text for k in ("queue", "review", "pending", "await")):
        return (
            f"There are currently {metrics.get('pending_review_count', 0)} emergency case(s) awaiting review, "
            f"{metrics.get('approved_or_funded_count', 0)} approved/funded case(s), and "
            f"{metrics.get('rejected_count', 0)} declined submission(s)."
        )

    if role == User.Role.SUPER_ADMIN and any(k in text for k in ("platform", "summary", "approval", "users", "admin")):
        return (
            f"Platform snapshot: {metrics.get('total_users', 0)} registered users, "
            f"{metrics.get('total_hospitals', 0)} partner hospitals ({metrics.get('pending_hospitals', 0)} pending verification), "
            f"{metrics.get('pending_cases', 0)} cases awaiting review, and "
            f"{_format_inr(pool['current_balance'])} in the Emergency Pool."
        )

    if any(k in text for k in ("pool", "reserve", "balance", "capacity")):
        return (
            f"The MedAidConnect Emergency Medical Pool currently holds {_format_inr(pool['current_balance'])} "
            f"({pool['fill_percentage']:.1f}% of its {_format_inr(pool['max_capacity'])} capacity). "
            f"Lifetime received: {_format_inr(pool['total_received'])}; disbursed directly to partner hospitals: "
            f"{_format_inr(pool['total_disbursed'])}."
        )

    if any(k in text for k in ("case", "emergenc", "patient", "urgent", "donate", "help")):
        if not cases:
            return (
                "There are currently no approved emergency cases open on the public feed. "
                "You can still support immediate surgical aid through the Emergency Medical Pool."
            )
        lines = [
            f"• {c['patient_name']} ({c['disease']}) at {c['hospital_name']} — "
            f"{_format_inr(c['amount_raised'])} raised of {_format_inr(c['amount_needed'])} [{c['priority']}]"
            for c in cases[:3]
        ]
        return (
            f"There are {context['approved_emergencies_count']} verified emergency case(s) open for support:\n"
            + "\n".join(lines)
        )

    if any(k in text for k in ("escrow", "misuse", "how", "verify", "ocr", "ipfs", "blockchain", "razorpay", "work")):
        return (
            "MedAidConnect follows a 4-stage zero-misuse workflow: "
            "(1) Super Admins verify each hospital license and bank account, "
            "(2) hospitals upload prescriptions with registered doctor signatures that undergo OpenCV/OCR checks and IPFS CID pinning, "
            "(3) Review Admins audit before publishing, and "
            "(4) verified Razorpay donations are logged on the Ethereum ledger and released only to partner hospital accounts."
        )

    return (
        f"Hello! I'm MedAid Assistant. Right now the Emergency Pool holds {_format_inr(pool['current_balance'])} "
        f"and {context['approved_emergencies_count']} verified emergency case(s) are live. "
        "Ask me about active cases, the Emergency Pool, hospital verification, escrow safety, or your dashboard workflow."
    )


def answer_chatbot_query(
    *,
    user: User | None,
    message: str,
    history: list[dict[str, str]],
) -> dict[str, Any]:
    context = build_role_scoped_context(user)
    gemini_reply = call_gemini(message, history, context)
    if gemini_reply:
        reply = gemini_reply
        engine = "gemini"
    else:
        reply = generate_deterministic_reply(message, context)
        engine = "fallback"

    return {
        "reply": reply,
        "engine": engine,
        "role": context["role"],
        "actions": suggest_actions(message, context),
        "suggestions": suggest_prompts(context),
    }
