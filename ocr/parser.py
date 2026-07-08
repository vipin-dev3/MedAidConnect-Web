import re


def extract_patient_name(text):
    """
    Improved extraction to handle noisy OCR like 'INFORMATION Patient Name Arjun Patel'
    """
    patterns = [
        # Match "Patient Name" or "Name" followed by colon/space and then characters
        r"Patient\s*Name\s*[:\s]*([A-Za-z ]+)",
        r"Name\s*[:\s]*([A-Za-z ]+)",
        # Specific match for the noisy pattern seen in screenshot
        r"INFORMATION\s*Patient\s*Name\s*([A-Za-z ]+)",
    ]

    for pattern in patterns:
        match = re.search(pattern, text, re.IGNORECASE)
        if match:
            name = match.group(1).strip()
            # Clean up potential remaining noise like 'Age Gender' or 'Age /'
            noise_pattern = r'\s+(?:Age|Gender|UHID|PAT|Gendcr)\b'
            name = re.split(noise_pattern, name, flags=re.IGNORECASE)[0].strip()
            return name

    return ""


def extract_hospital_name(text):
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


def extract_doctor_name(text):
    patterns = [
        r"Dr\.?\s+([A-Za-z ]+)",
        r"Doctor[:\s]+([A-Za-z ]+)"
    ]

    for pattern in patterns:
        match = re.search(pattern, text, re.IGNORECASE)
        if match:
            return match.group(1).strip()

    return ""


def is_phone_number(val):
    """Helper to check if a string looks like a 10-digit phone number."""
    clean = val.replace(".", "").replace(",", "").strip()
    return len(clean) >= 10 and clean.isdigit()


def extract_amount(text):
    """
    Improved amount extraction to prioritize 'Total Amount' and ignore phone numbers.
    """
    # 1. Look for explicit Total Amount line (highest priority)
    total_patterns = [
        r"Total\s*Amount.*?\s?(\d+(?:,\d+)*(?:\.\d+)?)",
        r"Total\s*\(.?\).*?\s?(\d+(?:,\d+)*(?:\.\d+)?)",
    ]

    for pattern in total_patterns:
        match = re.search(pattern, text, re.IGNORECASE)
        if match:
            amount_str = match.group(1)
            if not is_phone_number(amount_str):
                return amount_str.replace(",", "")

    # 2. Look for amount near currency markers as fallback
    pattern = r"(?:Rs\.?|INR|₹)?\s?(\d+(?:,\d+)*(?:\.\d+)?)"
    matches = re.findall(pattern, text)

    if matches:
        valid_amounts = []
        for m in matches:
            if not is_phone_number(m):
                val = m.replace(",", "")
                try:
                    valid_amounts.append(float(val))
                except (ValueError, TypeError):
                    continue

        if valid_amounts:
            # We assume the largest amount in a hospital bill that isn't a phone number is the total
            return str(max(valid_amounts))

    return None


def extract_diagnosis(text):
    patterns = [
        r"Diagnosis[:\s]+(.+)",
        r"Condition[:\s]+(.+)",
        r"Disease/Condition[:\s]+(.+)",
    ]

    for pattern in patterns:
        match = re.search(pattern, text, re.IGNORECASE)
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
