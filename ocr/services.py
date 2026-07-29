import hashlib
import os
import time
import logging
from django.utils import timezone
from .models import OCRResult
from .preprocessing import ImagePreprocessor
from .extraction import TextExtractor
from .signature import SignatureVerifier
from .verification_service import VerificationService
from .fraud_engine import detect_fraud
from .parser import (
    extract_patient_name,
    extract_hospital_name,
    extract_doctor_name,
    extract_amount,
    extract_diagnosis,
    extract_registration_number,
    extract_date,
    calculate_score,
    normalize_ocr_text
)

logger = logging.getLogger(__name__)

def get_file_hash(file_path):
    """Generates SHA256 hash of a file to detect duplicates."""
    sha256_hash = hashlib.sha256()
    with open(file_path, "rb") as f:
        for byte_block in iter(lambda: f.read(4096), b""):
            sha256_hash.update(byte_block)
    return sha256_hash.hexdigest()

def run_ocr(medical_document):
    """
    Orchestrates the offline OCR and verification flow.
    """
    file_path = medical_document.file.path
    emergency = medical_document.emergency_request
    start_time = time.time()
    
    # 1. Duplicate Detection
    file_hash = get_file_hash(file_path)
    is_duplicate = OCRResult.objects.filter(file_hash=file_hash).exclude(document=medical_document).exists()

    try:
        # Step 1: Preprocessing
        processed_image = ImagePreprocessor.process(file_path)
        
        # Step 2: Extraction (EasyOCR)
        blocks, ocr_confidence = TextExtractor.extract(processed_image)
        full_text = " ".join([b['text'] for b in blocks])
        logger.info(f"Full Extracted Text: {full_text[:500]}...") # Log first 500 chars
        
        # Step 3: Parsing (Regex)
        ocr_data = {
            "hospital_name": extract_hospital_name(full_text, target_hospital=emergency.hospital.name),
            "patient_name": extract_patient_name(full_text),
            "doctor_name": extract_doctor_name(full_text),
            "registration_no": extract_registration_number(full_text),
            "department": "",
            "disease": extract_diagnosis(full_text),
            "bill_amount": extract_amount(full_text),
            "confidence": ocr_confidence
        }
        
        # Step 4: Database Validation
        db_validation = VerificationService.validate_against_db(ocr_data)
        
        # Step 5: Signature Verification with Dynamic ROI
        doctor_id = None
        if db_validation["doctor_verified"]:
            from hospitals.models import Doctor
            doc = Doctor.objects.filter(registration_number__iexact=ocr_data["registration_no"]).first()
            if doc: doctor_id = doc.id
        
        if not doctor_id and emergency.doctor:
            doctor_id = emergency.doctor.id
            
        sig_results = {"score": 0, "status": "Not Detected"}
        signatory_results = {"score": 0, "status": "Not Detected"}
        
        if doctor_id:
            # ROI Strategy: Identify potential signature areas
            h, w = processed_image.shape[:2]
            
            for b in blocks:
                norm_block = normalize_ocr_text(b['text'])
                
                # Check for Doctor Signature
                if any(label in norm_block for label in ['signature', 'sign']):
                    y_coords = [point[1] for point in b['bbox']]
                    x_coords = [point[0] for point in b['bbox']]
                    y_min, y_max = min(y_coords), max(y_coords)
                    x_min, x_max = min(x_coords), max(x_coords)
                    
                    r_y_start, r_y_end = max(0, y_min - 200), min(h, y_max + 200)
                    r_x_start, r_x_end = max(0, x_min - 200), min(w, x_max + 500)
                    roi = processed_image[r_y_start:r_y_end, r_x_start:r_x_end]
                    
                    res = SignatureVerifier.verify(roi, doctor_id)
                    if res["status"] == "Verified":
                        sig_results = res

                # Check for Authorized Signatory
                if any(label in norm_block for label in ['authorized', 'signatory', 'stamp', 'administrator']):
                    y_coords = [point[1] for point in b['bbox']]
                    x_coords = [point[0] for point in b['bbox']]
                    y_min, y_max = min(y_coords), max(y_coords)
                    x_min, x_max = min(x_coords), max(x_coords)
                    
                    r_y_start, r_y_end = max(0, y_min - 250), min(h, y_max + 250)
                    r_x_start, r_x_end = max(0, x_min - 200), min(w, x_max + 400)
                    roi = processed_image[r_y_start:r_y_end, r_x_start:r_x_end]
                    
                    if SignatureVerifier.verify_presence(roi):
                        signatory_results = {"score": 100, "status": "Verified"}

        # Step 6: Overall Score
        # OCR Confidence (40%) + DB Validation (20%) + Doctor Signature (20%) + Signatory (20%)
        db_score = 100 if db_validation["overall_valid"] else (50 if db_validation["doctor_verified"] else 0)
        overall_score = (ocr_confidence * 0.4) + (db_score * 0.2) + (sig_results["score"] * 0.2) + (signatory_results["score"] * 0.2)

        processing_time = time.time() - start_time
        
        # Logging
        logger.info(f"OCR Complete: Time={processing_time:.2f}s, Conf={ocr_confidence}%, Sig={sig_results['score']}%, Signatory={signatory_results['score']}%")

        # Fraud Analysis
        form_data = {
            "patient_name": emergency.patient_name,
            "amount_needed": emergency.amount_needed,
            "is_duplicate": is_duplicate,
            "signatures": {
                "doctor": sig_results["status"] == "Verified",
                "signatory": signatory_results["status"] == "Verified"
            }
        }
        
        fraud = detect_fraud(
            text=full_text,
            patient_name=ocr_data["patient_name"],
            hospital_name=ocr_data["hospital_name"],
            doctor_name=ocr_data["doctor_name"],
            diagnosis=ocr_data["disease"],
            amount=ocr_data["bill_amount"],
            form_data=form_data,
            ocr_confidence=ocr_confidence
        )

        # 6. Blockchain Immutable Recording
        from blockchain.services import BlockchainService
        blockchain = BlockchainService()
        tx_hash = blockchain.record_manual_verification(
            verification_id=f"AI_{int(time.time())}",
            emergency_id=str(emergency.id),
            patient_name=ocr_data["patient_name"],
            result="AI_VERIFIED" if overall_score > 70 else "AI_FAILED",
            reviewer_name="AI_ENGINE"
        )

        # 7. Database Commit with Advanced Flags
        OCRResult.objects.update_or_create(
            document=medical_document,
            defaults={
                "extracted_text": full_text,
                "patient_name": ocr_data["patient_name"],
                "hospital_name": ocr_data["hospital_name"],
                "doctor_name": ocr_data["doctor_name"],
                "registration_number": ocr_data["registration_no"],
                "diagnosis": ocr_data["disease"],
                "bill_amount": ocr_data["bill_amount"] if ocr_data["bill_amount"] != "0" else None,
                "verification_score": round(overall_score, 2),
                "is_verified": overall_score > 70 and not is_duplicate,
                "fraud_score": fraud["score"],
                "fraud_level": fraud["level"],
                "fraud_reasons": fraud["reasons"] + db_validation["mismatches"],
                "is_duplicate": is_duplicate,
                "file_hash": file_hash,
                "doctor_verified": db_validation["doctor_verified"],
                "signature_detected": sig_results["status"] == "Verified",
                "signatory_verified": signatory_results["status"] == "Verified",
                "blockchain_hash": tx_hash
            }
        )

        evaluate_emergency_verification(emergency)

    except Exception as e:
        logger.error(f"OCR Pipeline Error: {str(e)}")
        raise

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

    # Support for Combined Document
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

    if not mandatory_docs:
        return

    if any(not hasattr(doc, "ocr_result") or doc.ocr_result is None for doc in mandatory_docs):
        if emergency.status == "PENDING":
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

    if suspicious or True: # Force all cases to UNDER_REVIEW for mandatory human audit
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

    # Auto-approval disabled: Legacy code below kept for reference only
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
