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
                    return text.find(chunk), chunk
    return -1, None

def extract_hospital_name(text):
    """
    Extracts hospital name by matching against known list.
    """
    hospitals = [
        "Apollo",
        "Fortis",
        "Manipal",
        "Aster",
        "Narayana",
        "City General Hospital"
    ]

    for hospital in hospitals:
        if hospital.lower() in text.lower():
            return hospital

    return ""

def clean_name_string(name):
    """
    Cleans a potential name string from common OCR noise.
    """
    # Remove professional titles
    name = re.sub(r'\b(?:Dr|Mr|Mrs|Ms|Miss|Prof|MD|MBBS|Physician|Surgeon)\.?\b', '', name, flags=re.IGNORECASE)
    # Remove single characters standing alone (like 'm' for male or 'f' for female)
    name = re.sub(r'\b[a-zA-Z]\b', '', name)
    # Remove special chars and non-alphabetic start/end
    name = re.sub(r'[^A-Za-z\s\.]', '', name)
    # Strip double spaces
    name = re.sub(r'\s+', ' ', name).strip()
    return name

def normalize_ocr_text(text):
    """
    Cleans up extremely messy OCR text by standardizing common character misreads
    and flattening whitespace.
    """
    # Character level standardizations for common OCR errors in medical docs
    t = text.lower()
    # Basic cleanup
    t = re.sub(r'[\s\n\r]+', ' ', t)
    
    # Common label character misreads
    replacements = {
        'palient': 'patient',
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
        'nol': 'male',
        'mol': 'male'
    }
    
    for old, new in replacements.items():
        t = t.replace(old, new)
        
    return t

def clean_name_string(name):
    """
    Extremely aggressive name cleaning.
    Removes medical noise, headers, and standalone characters.
    """
    # 1. Normalize whitespace and case
    n = re.sub(r'\s+', ' ', name).strip().lower()
    
    # 2. Remove common OCR prefixes that aren't part of the name
    prefixes = [
        r'information', r'patient', r'name', r'dr\.?', r'mr\.?', r'ms\.?', r'mrs\.?',
        r'physician', r'doctor', r'authorized', r'signatory'
    ]
    for p in prefixes:
        n = re.sub(rf'^{p}\b', '', n, flags=re.IGNORECASE).strip()
        n = re.sub(rf'^{p}\s*[:\-\|;]+', '', n, flags=re.IGNORECASE).strip()

    # 3. Aggressive character cleaning: keep only letters and single spaces
    n = re.sub(r'[^a-z\s]', '', n)
    
    # 4. Remove single characters (like 'm' for male) and short fragments
    words = n.split()
    cleaned_words = [w for w in words if len(w) > 1]
    
    # 5. Cap at 3 words (usually First Middle Last)
    final_name = " ".join(cleaned_words[:3])
    
    return final_name.title()

def extract_patient_name(text):
    """
    Greedy window extraction for patient name.
    """
    norm = normalize_ocr_text(text)
    labels = ["patient name", "patient", "name of patient", "patlent", "namc"]
    
    idx, _ = fuzzy_match_label(norm, labels)
    
    if idx != -1:
        # Take a larger window to ensure we get the full name
        window = norm[idx:idx + 100]
        # Remove the label part
        for label in labels:
            window = re.sub(rf'^{label}', '', window, flags=re.IGNORECASE).strip()
            
        # Extract until next hard boundary
        boundaries = r'\b(age|gender|uhid|pat|address|date|admission|emergency|contact|phone|birth|disease|condition|discuss)\b'
        parts = re.split(boundaries, window, flags=re.IGNORECASE)
        
        name_candidate = parts[0]
        cleaned = clean_name_string(name_candidate)
        if len(cleaned) > 2:
            return cleaned

    return ""

def extract_doctor_name(text):
    """
    Greedy window extraction for doctor name.
    """
    norm = normalize_ocr_text(text)
    labels = ["doctor name", "treating doctor", "physician", "doctor", "dr.", "namc dr"]
    
    idx, _ = fuzzy_match_label(norm, labels, threshold=0.8)
    
    if idx != -1:
        window = norm[idx:idx + 100]
        # Remove label
        for label in labels:
            window = re.sub(rf'^{label}', '', window, flags=re.IGNORECASE).strip()
            
        boundaries = r'\b(reg|registration|no|dept|department|general|surgery|signature|sign|authorized|hospital|physician|qualification)\b'
        parts = re.split(boundaries, window, flags=re.IGNORECASE)
        
        cleaned = clean_name_string(parts[0])
        if len(cleaned) > 2:
            return cleaned

    return ""

def extract_amount(text):
    """
    Multi-strategy amount extraction. 
    Handles '26,800.00' and '₹ 26800' formats.
    """
    norm = normalize_ocr_text(text)
    
    # Strategy 1: Fuzzy label matching for 'Total'
    # Added 'amount in words' as a boundary to stop early
    labels = ["total amount", "total", "bill amount", "amolmt", "tolsl", "tota1"]
    idx, _ = fuzzy_match_label(norm, labels, threshold=0.7)
    
    if idx != -1:
        content = norm[idx:idx + 60]
        # Ignore common registration numbers that might look like amounts
        content = re.sub(r'\b[a-z]{2,5}\d{3,}\b', '', content, flags=re.IGNORECASE)
        
        # Look for any number with decimals or 4+ digits
        match = re.search(r'(\d{1,3}(?:[,\s]\d{3})*(?:\.\d{1,2})?)', content)
        if match:
            clean = match.group(1).replace(',', '').replace(' ', '')
            try:
                num = float(clean)
                if 100 < num < 10000000:
                    return f"{num:.2f}"
            except ValueError:
                pass

    # Strategy 2: Absolute pattern search for money
    # Matches: ₹ 26,800.00, Rs. 26800, 26,800
    money_pattern = r'(?:rs|inr|₹|total|amount|amolmt)[^0-9]*(\d{1,3}(?:[,\s]\d{3})*(?:\.\d{1,2})?)'
    matches = re.findall(money_pattern, norm, re.IGNORECASE)
    if matches:
        valid_amounts = []
        for m in matches:
            # Check if it looks like a registration number (mixed letters/numbers)
            if re.search(r'[a-z]', m, re.IGNORECASE): continue

            clean = m.replace(',', '').replace(' ', '')
            try:
                num = float(clean)
                if 100 < num < 10000000:
                    valid_amounts.append(num)
            except ValueError:
                continue
        if valid_amounts:
            return f"{max(valid_amounts):.2f}"

    return "0.00"

def extract_diagnosis(text):
    """
    Fuzzy extraction for diagnosis to handle 'Discuss/Condition'.
    """
    labels = ["disease/condition", "condition", "diagnosis", "discuss/condition", "disease", "discuss"]
    normalized = re.sub(r'\s+', ' ', text)
    
    idx, matched_chunk = fuzzy_match_label(normalized, labels, threshold=0.7)
    
    if idx != -1:
        content = normalized[idx + len(matched_chunk):].strip()
        content = re.sub(r'^[:\-\s;\|]+', '', content).strip()
        
        # Stop at next section
        stop_keywords = [
            r'TREATING', r'TREATIMG', r'DOCTOR', r'BILLING', r'DETAILS', r'HOSPITAL', r'Description'
        ]
        
        diag = content
        for stop in stop_keywords:
            parts = re.split(rf'\b{stop}\b', diag, flags=re.IGNORECASE)
            diag = parts[0].strip()
            
        if len(diag) > 5:
            return diag

    return ""

def extract_registration_number(text):
    patterns = [
        r"Reg(?:istration)?(?:\s+No\.?|ist)?[:\s]+([A-Za-z0-9\-]+)",
        r"Hospital\s+Reg[:\s]+([A-Za-z0-9\-]+)"
    ]
    for pattern in patterns:
        match = re.search(pattern, text, re.IGNORECASE)
        if match:
            return match.group(1).strip()
    return ""

def extract_date(text, keyword):
    date_regex = r'(\d{1,2}[/\-]\d{1,2}[/\-]\d{2,4})'
    named_date_regex = r'(\d{1,2}\s+(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{2,4})'
    patterns = [
        rf"{keyword}[:\s]+{date_regex}",
        rf"{keyword}[:\s]+{named_date_regex}"
    ]
    for pattern in patterns:
        match = re.search(pattern, text, re.IGNORECASE)
        if match:
            return match.group(1).strip()
    return ""

def calculate_score(
    patient_name,
    hospital_name,
    diagnosis,
    amount,
    form_data=None
):
    score = 0

    if not form_data:
        if patient_name: score += 25
        if hospital_name: score += 25
        if amount: score += 25
        if diagnosis: score += 25
        return score

    # 1. Name Match (Partial)
    f_name = form_data.get('patient_name', '').lower().strip()
    p_name = patient_name.lower().strip()
    if p_name and f_name:
        if p_name in f_name or f_name in p_name:
            score += 25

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
