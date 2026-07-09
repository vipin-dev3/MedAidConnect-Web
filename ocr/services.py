import hashlib
import os
from django.utils import timezone
from .models import OCRResult
from .parser import (
    extract_patient_name,
    extract_hospital_name,
    extract_doctor_name,
    extract_amount,
    extract_diagnosis,
    extract_registration_number,
    extract_date,
    calculate_score
)
from .offline_ocr_service import OfflineOCRService
from .fraud_engine import (
    detect_fraud
)

def get_file_hash(file_path):
    """Generates SHA256 hash of a file to detect duplicates."""
    sha256_hash = hashlib.sha256()
    with open(file_path, "rb") as f:
        for byte_block in iter(lambda: f.read(4096), b""):
            sha256_hash.update(byte_block)
    return sha256_hash.hexdigest()

def run_ocr(medical_document):
    file_path = medical_document.file.path
    
    # 1. Phase 17: Duplicate Detection (Hashing)
    file_hash = get_file_hash(file_path)
    is_duplicate = OCRResult.objects.filter(file_hash=file_hash).exclude(document=medical_document).exists()

    try:
        # Use Offline OCR Service (EasyOCR + OpenCV)
        ocr_service = OfflineOCRService()
        text, signatures = ocr_service.get_text(file_path)
    except Exception as e:
        text = f"OCR Error: {str(e)}"
        signatures = {"doctor": False, "signatory": False}

    # 2. Data Extraction
    patient_name = extract_patient_name(text)
    hospital_name = extract_hospital_name(text)
    doctor_name = extract_doctor_name(text)
    diagnosis = extract_diagnosis(text)
    amount = extract_amount(text)
    reg_number = extract_registration_number(text)
    admission_date = extract_date(text, "Admission")
    discharge_date = extract_date(text, "Discharge")

    # 3. Preparation for Advanced Fraud Checks
    emergency = medical_document.emergency_request
    form_data = {
        "patient_name": emergency.patient_name,
        "amount_needed": emergency.amount_needed,
        "is_duplicate": is_duplicate,
        "signatures": signatures
    }

    # 4. Phase 17: Fraud Analysis
    fraud = detect_fraud(
        text=text,
        patient_name=patient_name,
        hospital_name=hospital_name,
        doctor_name=doctor_name,
        diagnosis=diagnosis,
        amount=amount,
        form_data=form_data
    )

    # 5. Database Commit with Advanced Flags
    OCRResult.objects.update_or_create(
        document=medical_document,
        defaults={
            "extracted_text": text,
            "patient_name": patient_name,
            "hospital_name": hospital_name,
            "doctor_name": doctor_name,
            "registration_number": reg_number,
            "admission_date": admission_date,
            "discharge_date": discharge_date,
            "diagnosis": diagnosis,
            "bill_amount": amount if amount else None,
            "verification_score": calculate_score(patient_name, hospital_name, diagnosis, amount, form_data=form_data),
            "is_verified": not fraud["is_duplicate"] and fraud["score"] < 20,
            "fraud_score": fraud["score"],
            "fraud_level": fraud["level"],
            "verified_by_ai": fraud["verified"],
            "fraud_reasons": fraud["reasons"],
            "is_duplicate": fraud["is_duplicate"],
            "ocr_form_mismatch": fraud["ocr_form_mismatch"],
            "file_hash": file_hash,
            "hospital_trust_score": 95, 
            "doctor_verified": bool(doctor_name) and signatures.get("doctor", False),
            "signature_detected": signatures.get("doctor", False) or signatures.get("signatory", False),
            "signatory_verified": signatures.get("signatory", False)
        }
    )

    evaluate_emergency_verification(emergency)


def evaluate_emergency_verification(emergency):
    """
    Aggregates mandatory document OCR results and decides whether the emergency
    can be auto-published or must enter the review queue.
    """
    mandatory_types = {
        "MEDICAL_REPORT",
        "DOCTOR_SIGNATURE",
        "BILL",
    }

    documents = list(emergency.documents.select_related("ocr_result").all())
    uploaded_types = {doc.document_type for doc in documents}

    # Support for Combined Document (Phase 17/18 enhancement)
    is_combined = "COMBINED_DOCUMENT" in uploaded_types
    
    if not is_combined and not mandatory_types.issubset(uploaded_types):
        if emergency.status == "PENDING":
            emergency.status = "OCR_PROCESSING"
            emergency.save(update_fields=["status", "updated_at"])
        return

    mandatory_docs = [
        doc for doc in documents
        if doc.document_type in mandatory_types or doc.document_type == "COMBINED_DOCUMENT"
    ]

    if any(not hasattr(doc, "ocr_result") for doc in mandatory_docs):
        emergency.status = "OCR_PROCESSING"
        emergency.save(update_fields=["status", "updated_at"])
        return

    results = [doc.ocr_result for doc in mandatory_docs]
    max_fraud_score = max(result.fraud_score for result in results)
    min_verification_score = min(result.verification_score for result in results)
    fraud_reasons = []
    suspicious = False

    for result in results:
        fraud_reasons.extend(result.fraud_reasons)
        if (
            result.fraud_score >= 20
            or result.is_duplicate
            or result.ocr_form_mismatch
            or not result.is_verified
        ):
            suspicious = True

    if max_fraud_score >= 60:
        fraud_level = "HIGH"
    elif max_fraud_score >= 20:
        fraud_level = "MEDIUM"
    else:
        fraud_level = "LOW"

    emergency.verification_score = min_verification_score
    emergency.fraud_score = max_fraud_score
    emergency.fraud_level = fraud_level
    emergency.fraud_summary = fraud_reasons

    if suspicious:
        emergency.status = "UNDER_REVIEW"
        emergency.ai_verified = False
        emergency.review_required = True
        emergency.save(update_fields=[
            "status",
            "ai_verified",
            "review_required",
            "verification_score",
            "fraud_score",
            "fraud_level",
            "fraud_summary",
            "updated_at",
        ])
        return

    emergency.status = "APPROVED"
    emergency.ai_verified = True
    emergency.review_required = False
    emergency.reviewed_at = timezone.now()
    emergency.save(update_fields=[
        "status",
        "ai_verified",
        "review_required",
        "verification_score",
        "fraud_score",
        "fraud_level",
        "fraud_summary",
        "reviewed_at",
        "updated_at",
    ])

    from pool.services import run_autonomous_allocation
    run_autonomous_allocation()
