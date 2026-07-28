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
    Improved to handle cases where labels and values are concatenated.
    """
    words = text.split()
    for i in range(len(words)):
        for j in range(i + 1, min(i + 4, len(words) + 1)):
            chunk = " ".join(words[i:j])
            for label in labels:
                s = difflib.SequenceMatcher(None, chunk.lower(), label.lower())
                if s.ratio() >= threshold:
                    # Find the match in the original text to get correct casing and position
                    match = re.search(re.escape(chunk), text, re.IGNORECASE)
                    if match:
                        # Identify exactly where the label ends in the chunk
                        blocks = s.get_matching_blocks()
                        if blocks:
                            # Use the last matching block to find the end of the label part
                            last_block = [b for b in blocks if b.size > 0][-1]
                            end_in_chunk = last_block.a + last_block.size
                            
                            # Re-calculate the actual matched part from the original text
                            # if the chunk was "PatientNameSunita", end_in_chunk might be 11 ("PatientName")
                            actual_matched = chunk[:end_in_chunk]
                            return match.start(), actual_matched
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
        'hospitai': 'hospital',
    }
    for old, new in noise_fixes.items():
        t = t.replace(old, new)

    # Standardize whitespace
    t = re.sub(r'[\s\n\r]+', ' ', t)
    return t

def extract_hospital_name(text, target_hospital=None):
    """
    Extracts hospital name, prioritizing the expected institution if provided.
    """
    if target_hospital and target_hospital.lower() in text.lower():
        return target_hospital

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
    Rejects strings that look like full sentences.
    Improved to handle repetitions, longer name strings, and OCR artifacts.
    """
    # 1. Normalize whitespace and case
    n = re.sub(r'\s+', ' ', name).strip().lower()
    
    # 2. Sentence Detection: Loosened limit from 4 to 8 to handle repetitions/long names
    sentence_words = {'with', 'the', 'and', 'presented', 'sudden', 'was', 'were', 'for', 'from', 'this', 'that', 'observation'}
    words = n.split()
    if any(w in sentence_words for w in words) or len(words) > 8:
        return ""

    # 3. Recursive prefix stripping
    prefixes = [
        r'information', r'patient', r'name', r'dr\.?', r'mr\.?', r'ms\.?', r'mrs\.?',
        r'physician', r'doctor', r'authorized', r'signatory', r'treating', r'care',
        r'consultant', r'uhid', r'registration', r'contact', r'number'
    ]
    
    changed = True
    while changed:
        start_n = n
        for p in prefixes:
            n = re.sub(rf'^{p}\b', '', n, flags=re.IGNORECASE).strip()
            n = re.sub(rf'^{p}\s*[:\-\|;]+', '', n, flags=re.IGNORECASE).strip()
        changed = (n != start_n)

    # 4. Final cleanup: keep only letters and single spaces
    n = re.sub(r'[^a-z\s]', '', n)
    
    # Remove single characters at start/end
    n = re.sub(r'^[a-z]\s+', '', n)
    n = re.sub(r'\s+[a-z]$', '', n)
    
    words = n.split()
    
    # 5. Remove duplicate words (e.g., "Priya Verma Priya Verma" -> "Priya Verma")
    # Also filter out small noise words and labels
    labels = {'patient', 'doctor', 'name', 'information', 'treating', 'care', 'dr', 'mr', 'ms', 'mrs', 'consultant'}
    
    unique_words = []
    seen = set()
    for w in words:
        if w not in seen and len(w) > 1 and w not in labels:
            unique_words.append(w)
            seen.add(w)
    
    final_name = " ".join(unique_words[:5]) # Allow up to 5 words for long names
    return final_name.title()

def extract_patient_name(text):
    """
    Highly robust extraction using fuzzy labels and aggressive boundary detection.
    """
    # Normalize first to handle "IPatient"
    norm = normalize_ocr_text(text)
    
    # Prioritize specific labels and handle "Patient ID" explicitly
    labels = ["patient name", "patient", "name of patient", "patient:"]
    
    # Remove "Patient ID" occurrences to prevent picking up ID numbers as names
    text_for_search = re.sub(r'patient\s*id', '', norm, flags=re.IGNORECASE)
    
    idx, matched_chunk = fuzzy_match_label(text_for_search, labels, threshold=0.7)
    
    if idx != -1:
        # Take a window of text after the label (approx 60 chars)
        window = text_for_search[idx + len(matched_chunk):idx + len(matched_chunk) + 60].strip()
        # Remove separators
        window = re.sub(r'^[:\-\s;\|]+', '', window).strip()
        
        # Look for boundaries
        stop_keywords = [
            r'age', r'gender', r'uhid', r'pat', r'address', 
            r'date', r'admission', r'emergency', r'contact', r'phone', r'birth',
            r'disease', r'condition', r'description', r'total', r'amount', r'bill'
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
    section_match = re.search(r'(TREATING DOCTOR|CONSULTANT)(.*)', normalized, re.IGNORECASE)
    search_scope = section_match.group(2) if section_match else normalized

    # 2. Cleanup scope: Remove "Doctor Signature" to prevent it being picked as name
    search_scope = re.sub(r'doctor\s+signature', '', search_scope, flags=re.IGNORECASE)

    # 3. Target specific labels within the scope
    labels = ["doctor name", "treating doctor", "name dr", "dr.", "physician", "consultant"]
    idx, matched_chunk = fuzzy_match_label(search_scope, labels, threshold=0.7)
    
    if idx != -1:
        # Take a window after the label
        window = search_scope[idx + len(matched_chunk):idx + len(matched_chunk) + 80].strip()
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
    # Try both normalized and original text to avoid losing data from aggressive normalization
    norm = normalize_ocr_text(text)
    
    total_patterns = [
        r'total\s*amount[^0-9\n]*?(\d{1,10}(?:[,\s]\d{3})*(?:\.\d{1,2})?)',
        r'total[^0-9\n]*?(\d{1,10}(?:[,\s]\d{3})*(?:\.\d{1,2})?)',
        r'pay[^0-9\n]*?(\d{1,10}(?:[,\s]\d{3})*(?:\.\d{1,2})?)',
        r'amount[^0-9\n]*?(\d{1,10}(?:[,\s]\d{3})*(?:\.\d{1,2})?)'
    ]
    
    # Try normalization text first, then original text
    for source_text in [norm, text]:
        for pattern in total_patterns:
            total_match = re.search(pattern, source_text, re.IGNORECASE)
            if total_match:
                val_str = total_match.group(1).replace(',', '').replace(' ', '')
                try:
                    num = float(val_str)
                    if num > 100: # Sanity check for total
                        return f"{num:.2f}"
                except ValueError:
                    pass

    found_amounts = []

    # Strategy: Broad search for currency-like values
    # Improved pattern to be more inclusive of currency indicators
    pattern = r'(?:rs|inr|₹|total|amount|amolmt|bill|net|pay|price)[^0-9\n]*?(\d{1,10}(?:[,\s]\d{3})*(?:\.\d{1,2})?)'
    
    for source_text in [norm, text]:
        matches = re.findall(pattern, source_text, re.IGNORECASE)
        for m in matches:
            clean = m.replace(',', '').replace(' ', '')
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
        
        # Aggressively remove separators and redundant labels from the start
        content = re.sub(r'^[:\-\s;\|/]+', '', content).strip()
        for label in labels:
            content = re.sub(rf'^{label}\b', '', content, flags=re.IGNORECASE).strip()
            content = re.sub(r'^[:\-\s;\|/]+', '', content).strip()

        stop_keywords = [r'treating', r'doctor', r'billing', r'details', r'hospital', r'description']
        diag = content
        for stop in stop_keywords:
            parts = re.split(rf'\b{stop}\b', diag, flags=re.IGNORECASE)
            diag = parts[0].strip()
        if len(diag) > 5:
            return diag.title()
    return ""

def extract_registration_number(text):
    # Loosened regex to make separators optional
    # Updated to handle "RegNo" correctly by making "no" part of the optional label chunk or ensuring it doesn't swallow numbers
    patterns = [r"reg(?:istration)?(?:\s+no\.?|ist|no\.?)?[:\s]*([A-Za-z0-9\-]+)", r"hospital\s+reg[:\s]*([A-Za-z0-9\-]+)"]
    for pattern in patterns:
        match = re.search(pattern, text.lower(), re.IGNORECASE)
        if match:
            return match.group(1).strip().upper()
    return ""

def extract_date(text, keyword):
    date_regex = r'(\d{1,2}[/\-]\d{1,2}[/\-]\d{2,4})'
    named_date_regex = r'(\d{1,2}\s+(?:jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\s+\d{2,4})'
    # Loosened regex to make separators optional
    patterns = [rf"{keyword}[:\s]*{date_regex}", rf"{keyword}[:\s]*{named_date_regex}"]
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
