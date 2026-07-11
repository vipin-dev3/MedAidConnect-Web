import hashlib
import difflib

def detect_fraud(
    text,
    patient_name,
    hospital_name,
    doctor_name,
    diagnosis,
    amount,
    form_data=None,
    file_content=None
):
    """
    Advanced Phase 17 Fraud Detection Engine.
    Performs multi-vector analysis on medical records.
    """
    score = 0
    reasons = []
    
    # 1. Basic Extraction Checks
    if not hospital_name:
        score += 25
        reasons.append("Hospital branding not detected on document.")
    
    if not doctor_name:
        score += 15
        reasons.append("Physician name not detected.")
    
    # Signature Check (Phase 17)
    # Fixed Logic: Only report if signatures aren't detected
    signatures = form_data.get('signatures', {}) if form_data else {}
    if not signatures.get("doctor"):
        # We only penalize if it's truly not found
        score += 20
        reasons.append("Doctor signature not detected in required area.")
    
    if not signatures.get("signatory"):
        score += 15
        reasons.append("Authorized signatory stamp/signature missing.")

    if not patient_name:
        score += 20
        reasons.append("Patient name missing or illegible.")

    # 2. OCR vs Form Mismatch (Phase 17)
    ocr_mismatch = False
    if form_data:
        # Check Patient Name Mismatch (Fuzzy)
        if patient_name and form_data.get('patient_name'):
            ratio = difflib.SequenceMatcher(None, patient_name.lower(), form_data.get('patient_name').lower()).ratio()
            if ratio < 0.8: # Threshold for mismatch
                score += 30
                ocr_mismatch = True
                reasons.append(f"NAME MISMATCH: Form says '{form_data.get('patient_name')}', Document says '{patient_name}'")
        
        # Check Amount Mismatch
        if amount and form_data.get('amount_needed'):
            form_amt = float(form_data.get('amount_needed'))
            ocr_amt = float(amount)
            if abs(form_amt - ocr_amt) > 10: # Small buffer for rounding
                score += 25
                ocr_mismatch = True
                reasons.append(f"AMOUNT MISMATCH: Form needs ₹{form_amt}, Document bills ₹{ocr_amt}")

    # 3. Duplicate Report Detection (Phase 17)
    # Note: File hash lookup happens in services.py, but we use the result here
    is_duplicate = form_data.get('is_duplicate', False) if form_data else False
    if is_duplicate:
        score += 100 # Critical Failure
        reasons.append("CRITICAL: This document has been used for another case previously.")

    # 4. Content Density Check
    if len(text.strip()) < 50:
        score += 15
        reasons.append("Insufficient text density; document may be blank or poor quality.")

    # Final Level Calculation
    if score < 20:
        level = "LOW"
    elif score < 60:
        level = "MEDIUM"
    else:
        level = "HIGH"

    return {
        "score": min(score, 100),
        "level": level,
        "reasons": reasons,
        "verified": score < 20,
        "ocr_form_mismatch": ocr_mismatch,
        "is_duplicate": is_duplicate
    }
