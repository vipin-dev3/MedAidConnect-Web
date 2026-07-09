import re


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


def extract_patient_name(text):
    """
    Final refinement for patient name extraction.
    Ensures 'Arjun Patel' is not truncated to just 'Patel'.
    """
    normalized = re.sub(r'\s+', ' ', text)
    
    patterns = [
        # Explicit labels (Highest priority)
        r"Patient\s*Name\s*[:\-\s]+([A-Za-z ]+)",
        r"Name\s*[:\-\s]+([A-Za-z ]+)",
        # Noisy pattern seen in screenshots
        r"INFORMATION\s*Patient\s*Name\s*([A-Za-z ]+)",
    ]

    for pattern in patterns:
        match = re.search(pattern, normalized, re.IGNORECASE)
        if match:
            name = match.group(1).strip()
            
            # Use specific boundary list for truncation
            stop_keywords = [
                r'Age', r'Agc', r'Gender', r'Gendcr', r'UHID', r'PAT', r'Address', 
                r'Date', r'Admission', r'Emergency', r'Contact', r'Phone', r'Birth'
            ]
            
            for stop in stop_keywords:
                parts = re.split(rf'\b{stop}\b', name, flags=re.IGNORECASE)
                name = parts[0].strip()
            
            # Clean up noise
            name = re.sub(r'^[^A-Za-z]+|[^A-Za-z]+$', '', name).strip()
            
            if len(name) > 2:
                # If we found a multi-word name, return it
                return name

    return ""


def extract_doctor_name(text):
    """
    Final refinement for doctor name extraction.
    Prevents truncation to just 'ess' or roles.
    """
    normalized = re.sub(r'\s+', ' ', text)
    
    patterns = [
        # Match 'Dr.' followed by name
        r"Dr\.?\s*([A-Za-z ]+)",
        # Match 'Doctor Name' label
        r"Doctor\s*Name\s*[:\-\s]+([A-Za-z ]+)",
        # Messy OCR specific
        r"Nam[ce]\s*Dr\s*([A-Za-z ]+)",
    ]

    for pattern in patterns:
        match = re.search(pattern, normalized, re.IGNORECASE)
        if match:
            name = match.group(1).strip()
            
            # Truncation boundaries
            stop_keywords = [
                r'Reg', r'Registration', r'No', r'Dept', r'Department', 
                r'General', r'Surgery', r'Orthopedics', r'Neurology', 
                r'Cardiology', r'Dorinert', r'Conrral', r'MBBS', r'MD',
                r'Hospital', r'Physician'
            ]
            
            for stop in stop_keywords:
                parts = re.split(rf'\b{stop}\b', name, flags=re.IGNORECASE)
                name = parts[0].strip()
            
            name = re.sub(r'^[^A-Za-z]+|[^A-Za-z]+$', '', name).strip()

            if len(name) > 2:
                return name

    return ""


def is_phone_number(val):
    """
    Helper to check if a string looks like a 10-12 digit phone number.
    Amounts with decimals are not treated as phone numbers.
    """
    if "." in val:
        return False
    clean = val.replace(",", "").replace(" ", "").strip()
    return 10 <= len(clean) <= 13 and clean.isdigit()


def extract_amount(text):
    """
    Improved amount extraction to prioritize 'Total Amount' and ignore phone numbers.
    Handles common OCR typos like 'Tolsl Amolmt'.
    """
    # 1. Look for explicit Total Amount line (highest priority)
    # Using [^0-9]* to skip non-digit characters between label and value
    total_patterns = [
        r"(?:Total|Tolsl|Totsl|Tota1|To1a1)\s*(?:Amount|Amolmt|Amotmt|Amoun1)[^0-9]*(\d+(?:,\d+)*(?:\.\d+)?)",
        r"Total\s*\(.?\)[^0-9]*(\d+(?:,\d+)*(?:\.\d+)?)",
    ]

    for pattern in total_patterns:
        match = re.search(pattern, text, re.IGNORECASE)
        if match:
            amount_str = match.group(1)
            if not is_phone_number(amount_str):
                return amount_str.replace(",", "")

    # 2. Look for amount near currency markers as fallback
    # Made currency marker mandatory or near "Total"
    pattern = r"(?:Rs\.?|INR|₹|Total)\s*[:\- ]*(\d+(?:,\d+)*(?:\.\d+)?)"
    matches = re.findall(pattern, text, re.IGNORECASE)

    if matches:
        valid_amounts = []
        for m in matches:
            if not is_phone_number(m):
                val = m.replace(",", "")
                try:
                    num = float(val)
                    if 100 < num < 10000000:
                        valid_amounts.append(num)
                except (ValueError, TypeError):
                    continue

        if valid_amounts:
            return str(max(valid_amounts))

    return None


def extract_diagnosis(text):
    """
    Extracts diagnosis but stops at next section markers to avoid capturing the whole doc.
    """
    patterns = [
        r"Diagnosis[:\s]+(.*?)(?=TREATING|TREATIMG|DOCTOR|BILLING|DETAILS|HOSPITAL|$)",
        r"Condition[:\s]+(.*?)(?=TREATING|TREATIMG|DOCTOR|BILLING|DETAILS|HOSPITAL|$)",
        r"Disease/Condition[:\s]+(.*?)(?=TREATING|TREATIMG|DOCTOR|BILLING|DETAILS|HOSPITAL|$)",
    ]

    for pattern in patterns:
        match = re.search(pattern, text, re.IGNORECASE | re.DOTALL)
        if match:
            return match.group(1).strip()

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
    """
    Calculates verification score.
    If form_data is provided, it performs actual string/value matching.
    """
    score = 0

    if not form_data:
        # Fallback to presence-only scoring if no comparison data
        if patient_name:
            score += 25
        if hospital_name:
            score += 25
        if amount:
            score += 25
        if diagnosis:
            score += 25
        return score

    # 1. Name Match (Partial)
    f_name = form_data.get('patient_name', '').lower()
    if patient_name and f_name:
        if patient_name.lower() in f_name or f_name in patient_name.lower():
            score += 25

    # 2. Hospital Match (Presence)
    if hospital_name:
        score += 25

    # 3. Amount Match
    f_amount = float(form_data.get('amount_needed', 0))
    try:
        o_amount = float(amount) if amount else 0
        if abs(f_amount - o_amount) < 10:  # Allow small rounding difference
            score += 25
    except (ValueError, TypeError):
        pass

    # 4. Diagnosis Match (Presence)
    if diagnosis:
        score += 25

    return score
