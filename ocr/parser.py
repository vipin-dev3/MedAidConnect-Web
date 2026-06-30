import re


def extract_patient_name(text):

    patterns = [
        r"Patient[:\s]+([A-Za-z ]+)",
        r"Name[:\s]+([A-Za-z ]+)"
    ]

    for pattern in patterns:

        match = re.search(
            pattern,
            text,
            re.IGNORECASE
        )

        if match:

            return match.group(1).strip()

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

        match = re.search(
            pattern,
            text,
            re.IGNORECASE
        )

        if match:

            return match.group(1).strip()

    return ""


def extract_amount(text):

    pattern = r"(?:Rs\.?|INR)?\s?(\d+(?:,\d+)*(?:\.\d+)?)"

    matches = re.findall(
        pattern,
        text
    )

    if matches:

        amount = matches[-1]

        return amount.replace(
            ",",
            ""
        )

    return None


def extract_diagnosis(text):

    patterns = [
        r"Diagnosis[:\s]+(.+)",
        r"Condition[:\s]+(.+)"
    ]

    for pattern in patterns:

        match = re.search(
            pattern,
            text,
            re.IGNORECASE
        )

        if match:

            return match.group(1).strip()

    return ""


def calculate_score(
    patient_name,
    hospital_name,
    diagnosis,
    amount
):

    score = 0

    if patient_name:
        score += 25

    if hospital_name:
        score += 25

    if amount:
        score += 25

    if diagnosis:
        score += 25

    return score