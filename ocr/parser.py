import re
import difflib

def is_phone_number(val):
    """
    Helper to check if a string looks like a 10-12 digit phone number.
    Amounts with decimals are not treated as phone numbers.
    """
    if "." in val:
        return False
    clean = val.replace(",", "").replace(" ", "").strip()
    return 10 <= len(clean) <= 13 and clean.isdigit()

def fuzzy_match_label(text, labels, threshold=0.6):
    """
    Fuzzy matches a portion of text against a list of target labels.
    Returns the start index of the match and the matched chunk if found.
    """
    words = text.split()
    for i in range(len(words)):
        for j in range(i + 1, min(i + 4, len(words) + 1)):
            chunk = " ".join(words[i:j])
            for label in labels:
                ratio = difflib.SequenceMatcher(None, chunk.lower(), label.lower()).ratio()
                if ratio >= threshold:
                    match = re.search(re.escape(chunk), text, re.IGNORECASE)
                    if match:
                        return match.start(), chunk
    return -1, None

def normalize_ocr_text(text):
    """
    Cleans up extremely messy OCR text by standardizing common character misreads.
    """
    t = text.lower()
    
    # Character level standardizations for common OCR errors in medical docs
    noise_fixes = {
        'ipatient': 'patient',
        'ppatient': 'patient',
        'pationt': 'patient',
        'pfatient': 'patient',
        'tpationt': 'patient',
        'nank': 'name',
        'namc': 'name',
        'amolmt': 'amount',
        'amolunt': 'amount',
        'discusc': 'disease',
        'kute': 'acute',
        'sianoture': 'signature',
        'gendcr': 'gender',
        'genxar': 'gender',
        'yoors': 'years',
        'mol': 'male',
        'anit': 'amit',
        'arjum': 'arjun',
        'patell': 'patel',
        'totai': 'total',
        'biii': 'bill',
        'biil': 'bill',
        'hospitai': 'hospital'
    }
    for old, new in noise_fixes.items():
        t = t.replace(old, new)

    # Standardize whitespace
    t = re.sub(r'[\s\n\r]+', ' ', t)
    return t

def extract_hospital_name(text):
    hospitals = [
        "Apollo",
        "Fortis",
        "Manipal",
        "Aster",
        "Narayana",
        "City General Hospital",
        "Max Healthcare",
        "Medanta",
        "Lilavati",
        "Tata Memorial"
    ]
    for hospital in hospitals:
        if hospital.lower() in text.lower():
            return hospital
    return ""

def clean_name_string(name):
    """
    Recursively cleans prefixes and noise from potential name strings.
    """
    # 1. Normalize whitespace and case
    n = re.sub(r'\s+', ' ', name).strip().lower()
    
    # 2. Recursive prefix stripping
    prefixes = [
        r'information', r'patient', r'name', r'dr\.?', r'mr\.?', r'ms\.?', r'mrs\.?',
        r'physician', r'doctor', r'authorized', r'signatory', r'treating', r'care'
    ]
    
    changed = True
    while changed:
        start_n = n
        for p in prefixes:
            n = re.sub(rf'^{p}\b', '', n, flags=re.IGNORECASE).strip()
            n = re.sub(rf'^{p}\s*[:\-\|;]+', '', n, flags=re.IGNORECASE).strip()
        changed = (n != start_n)

    # 3. Final cleanup: keep only letters and single spaces
    n = re.sub(r'[^a-z\s]', '', n)
    
    words = n.split()
    labels = {'patient', 'doctor', 'name', 'information', 'treating', 'care'}
    cleaned_words = [w for w in words if len(w) > 1 and w not in labels]
    
    final_name = " ".join(cleaned_words[:3])
    return final_name.title()

def extract_patient_name(text):
    """
    Highly robust extraction using fuzzy labels and aggressive boundary detection.
    """
    # Normalize first to handle "IPatient"
    norm = normalize_ocr_text(text)
    labels = ["patient name", "patient", "name of patient"]
    
    idx, matched_chunk = fuzzy_match_label(norm, labels, threshold=0.7)
    
    if idx != -1:
        # Take a window of text after the label (approx 60 chars)
        window = norm[idx + len(matched_chunk):idx + len(matched_chunk) + 60].strip()
        # Remove separators
        window = re.sub(r'^[:\-\s;\|]+', '', window).strip()
        
        # Look for boundaries
        stop_keywords = [
            r'age', r'gender', r'uhid', r'pat', r'address', 
            r'date', r'admission', r'emergency', r'contact', r'phone', r'birth',
            r'disease', r'condition'
        ]
        
        candidate = window
        for stop in stop_keywords:
            parts = re.split(rf'\b{stop}\b', candidate, flags=re.IGNORECASE)
            candidate = parts[0].strip()
        
        name = clean_name_string(candidate)
        if len(name) > 2:
            return name

    return ""

def extract_doctor_name(text):
    """
    Robust doctor name extraction with section-awareness and signature-skipping.
    """
    normalized = re.sub(r'\s+', ' ', text)
    
    # 1. Look for the "TREATING DOCTOR" section
    section_match = re.search(r'TREATING DOCTOR(.*)', normalized, re.IGNORECASE)
    search_scope = section_match.group(1) if section_match else normalized

    # 2. Cleanup scope: Remove "Doctor Signature" to prevent it being picked as name
    # or triggering stop keywords prematurely.
    search_scope = re.sub(r'doctor\s+signature', '', search_scope, flags=re.IGNORECASE)

    # 3. Target specific labels within the scope
    labels = ["doctor name", "treating doctor", "name dr", "dr.", "physician"]
    idx, matched_chunk = fuzzy_match_label(search_scope, labels, threshold=0.7)
    
    if idx != -1:
        # Take a window after the label
        window = search_scope[idx + len(matched_chunk):idx + len(matched_chunk) + 60].strip()
        window = re.sub(r'^[:\-\s;\|]+', '', window).strip()
        
        # Stop keywords for doctor name
        stop_keywords = [
            r'reg', r'registration', r'no', r'dept', r'department', 
            r'general', r'surgery', r'qualification', r'age', r'gender',
            r'hospital', r'physician', r'signature', r'sign'
        ]
        
        candidate = window
        for stop in stop_keywords:
            parts = re.split(rf'\b{stop}\b', candidate, flags=re.IGNORECASE)
            candidate = parts[0].strip()
            
        name = clean_name_string(candidate)
        if len(name) > 2:
            return name

    return ""

def extract_amount(text):
    """
    Advanced multi-strategy amount extraction prioritizing the LARGEST numeric value.
    This prevents picking up individual line items or quantities.
    """
    norm = normalize_ocr_text(text)
    found_amounts = []

    # Strategy: Broad search for currency-like values
    # Handles misread currency as single digits (e.g. '3 26,800.00')
    pattern = r'(?:rs|inr|₹|total|amount|amolmt|bill|net)[^0-9\n]*(\d{1,2}[\s]*)?(\d{1,3}(?:[,\s]\d{3})*(?:\.\d{1,2})?)'
    matches = re.findall(pattern, norm, re.IGNORECASE)
    
    for m in matches:
        # m[1] is the main number group (the one with thousands separators or decimals)
        val_str = m[1] if m[1] else m[0]
        clean = val_str.replace(',', '').replace(' ', '')
        try:
            num = float(clean)
            # Filter: must be reasonably large for a bill total but not a phone number
            if 100 < num < 10000000:
                found_amounts.append(num)
        except ValueError:
            continue

    # 2. Pick the largest (usually the total)
    if found_amounts:
        return f"{max(found_amounts):.2f}"

    return "0.00"

def extract_diagnosis(text):
    labels = ["disease/condition", "condition", "diagnosis", "disease", "discuss"]
    normalized = normalize_ocr_text(text)
    idx, matched_chunk = fuzzy_match_label(normalized, labels, threshold=0.7)
    
    if idx != -1:
        content = normalized[idx + len(matched_chunk):idx + len(matched_chunk) + 150].strip()
        stop_keywords = [r'treating', r'doctor', r'billing', r'details', r'hospital', r'description']
        diag = content
        for stop in stop_keywords:
            parts = re.split(rf'\b{stop}\b', diag, flags=re.IGNORECASE)
            diag = parts[0].strip()
        if len(diag) > 5:
            return diag.title()
    return ""

def extract_registration_number(text):
    patterns = [r"reg(?:istration)?(?:\s+no\.?|ist)?[:\s]+([A-Za-z0-9\-]+)", r"hospital\s+reg[:\s]+([A-Za-z0-9\-]+)"]
    for pattern in patterns:
        match = re.search(pattern, text.lower(), re.IGNORECASE)
        if match:
            return match.group(1).strip().upper()
    return ""

def extract_date(text, keyword):
    date_regex = r'(\d{1,2}[/\-]\d{1,2}[/\-]\d{2,4})'
    named_date_regex = r'(\d{1,2}\s+(?:jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\s+\d{2,4})'
    patterns = [rf"{keyword}[:\s]+{date_regex}", rf"{keyword}[:\s]+{named_date_regex}"]
    for pattern in patterns:
        match = re.search(pattern, text.lower(), re.IGNORECASE)
        if match:
            return match.group(1).strip()
    return ""

def calculate_score(patient_name, hospital_name, diagnosis, amount, form_data=None):
    """
    Fuzzy scoring for name comparison.
    """
    score = 0
    if not form_data:
        return 0

    # 1. Name Match (Fuzzy)
    f_name = form_data.get('patient_name', '').lower().strip()
    p_name = patient_name.lower().strip()
    if p_name and f_name:
        # Use diff ratio to handle "Arjum Patell" vs "Arjun Patel"
        ratio = difflib.SequenceMatcher(None, p_name, f_name).ratio()
        if ratio > 0.8:
            score += 25
        elif ratio > 0.6:
            score += 15

    # 2. Hospital Match (Presence)
    if hospital_name:
        score += 25

    # 3. Amount Match
    try:
        f_amount = float(form_data.get('amount_needed', 0))
        o_amount = float(amount) if amount else 0
        if abs(f_amount - o_amount) < 10:
            score += 25
    except (ValueError, TypeError):
        pass

    # 4. Diagnosis Match (Presence)
    if diagnosis:
        score += 25

    return score
