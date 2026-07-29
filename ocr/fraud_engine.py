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
    ocr_confidence=100.0,
    file_content=None
):
    """
    Advanced Phase 17 Fraud Detection Engine.
    Refined for higher accuracy and fewer false positives.
    """
    score = 0
    reasons = []
    
    # OCR Engine Confidence Multiplier
    # If the engine itself is unsure, we reduce the penalty weight of missing labels
    confidence_factor = 1.0 if ocr_confidence > 70 else 0.5

    # 1. Basic Extraction Checks
    if not hospital_name:
        score += int(25 * confidence_factor)
        reasons.append("Hospital branding not detected on document.")
    
    if not doctor_name:
        score += int(15 * confidence_factor)
        reasons.append("Physician name not detected.")
    
    # Signature Check
    signatures = form_data.get('signatures', {}) if form_data else {}
    if not signatures.get("doctor"):
        score += 20
        reasons.append("Doctor signature not detected in required area.")
    
    if not signatures.get("signatory"):
        score += 15
        reasons.append("Authorized signatory stamp/signature missing.")

    if not patient_name:
        score += 20
        reasons.append("Patient name missing or illegible.")

    # 2. OCR vs Form Mismatch (Levenshtein Fuzzy Matching)
    ocr_mismatch = False
    if form_data:
        # Check Patient Name Mismatch (Fuzzy)
        if patient_name and form_data.get('patient_name'):
            ratio = difflib.SequenceMatcher(None, patient_name.lower(), form_data.get('patient_name').lower()).ratio()
            if ratio < 0.75: # Lowered from 0.8 for better tolerance
                score += 30
                ocr_mismatch = True
                reasons.append(f"NAME MISMATCH: Form says '{form_data.get('patient_name')}', Document says '{patient_name}' (Fuzzy Match: {int(ratio*100)}%)")
        
        # Check Amount Mismatch (Proportional Buffer)
        if amount and form_data.get('amount_needed'):
            try:
                form_amt = float(form_data.get('amount_needed'))
                ocr_amt = float(amount)
                
                # Dynamic Buffer: 5% or 100 rupees, whichever is higher
                buffer = max(100.0, form_amt * 0.05)
                
                if ocr_amt < form_amt - buffer:
                    # Penalize only if document amount is lower than requested
                    score += 25
                    ocr_mismatch = True
                    reasons.append(f"INSUFFICIENT PROOF: Form needs ₹{form_amt}, Document only shows ₹{ocr_amt} (Missing: ₹{round(form_amt - ocr_amt, 2)})")
                elif ocr_amt > form_amt + buffer:
                    # Informational note if document covers more than needed
                    reasons.append(f"NOTE: Document covers full requested amount (Surplus: ₹{round(ocr_amt - form_amt, 2)})")
            except (ValueError, TypeError):
                pass

    # 3. Duplicate Report Detection
    is_duplicate = form_data.get('is_duplicate', False) if form_data else False
    if is_duplicate:
        score += 100 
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
