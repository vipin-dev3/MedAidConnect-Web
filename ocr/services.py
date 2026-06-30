import pytesseract
import hashlib
from PIL import Image
from .models import OCRResult
from .parser import (
    extract_patient_name,
    extract_hospital_name,
    extract_doctor_name,
    extract_amount,
    extract_diagnosis,
    calculate_score
)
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
    image_path = medical_document.file.path
    
    # 1. Phase 17: Duplicate Detection (Hashing)
    file_hash = get_file_hash(image_path)
    is_duplicate = OCRResult.objects.filter(file_hash=file_hash).exclude(document=medical_document).exists()

    try:
        image = Image.open(image_path)
        text = pytesseract.image_to_string(image)
    except Exception as e:
        text = f"OCR Error: {str(e)}"

    # 2. Data Extraction
    patient_name = extract_patient_name(text)
    hospital_name = extract_hospital_name(text)
    doctor_name = extract_doctor_name(text)
    diagnosis = extract_diagnosis(text)
    amount = extract_amount(text)

    # 3. Preparation for Advanced Fraud Checks
    emergency = medical_document.emergency_request
    form_data = {
        "patient_name": emergency.patient_name,
        "amount_needed": emergency.amount_needed,
        "is_duplicate": is_duplicate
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
            "diagnosis": diagnosis,
            "bill_amount": amount if amount else None,
            "verification_score": calculate_score(patient_name, hospital_name, diagnosis, amount),
            "is_verified": not fraud["is_duplicate"] and fraud["score"] < 20,
            "fraud_score": fraud["score"],
            "fraud_level": fraud["level"],
            "verified_by_ai": fraud["verified"],
            "fraud_reasons": fraud["reasons"],
            "is_duplicate": fraud["is_duplicate"],
            "ocr_form_mismatch": fraud["ocr_form_mismatch"],
            "file_hash": file_hash,
            "hospital_trust_score": 95, # Simulated Score
            "doctor_verified": bool(doctor_name) # Simulated Verification
        }
    )

    # Phase 4: Autonomous Approval Logic
    # High confidence cases are auto-approved
    if fraud["score"] < 10 and not fraud["is_duplicate"]:
        if emergency.status == "PENDING":
            emergency.status = "APPROVED"
            emergency.save()
