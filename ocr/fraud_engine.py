def detect_fraud(

    text,

    patient_name,

    hospital_name,

    diagnosis,

    amount

):

    score = 0

    reasons = []

    if not hospital_name:

        score += 25

        reasons.append(
            "Hospital not detected"
        )

    if not patient_name:

        score += 25

        reasons.append(
            "Patient name missing"
        )

    if not diagnosis:

        score += 20

        reasons.append(
            "Diagnosis missing"
        )

    if not amount:

        score += 20

        reasons.append(
            "Bill amount missing"
        )

    if len(text.strip()) < 30:

        score += 10

        reasons.append(
            "Very little text extracted"
        )

    if score < 30:

        level = "LOW"

    elif score < 70:

        level = "MEDIUM"

    else:

        level = "HIGH"

    return {

        "score": score,

        "level": level,

        "reasons": reasons,

        "verified": score < 30

    }