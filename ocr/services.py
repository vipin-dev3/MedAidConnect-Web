import pytesseract

from PIL import Image

from .models import OCRResult

from .parser import (

    extract_patient_name,

    extract_hospital_name,

    extract_amount,

    extract_diagnosis,

    calculate_score

)

from .fraud_engine import (

    detect_fraud

)


def run_ocr(

    medical_document

):

    image_path = (

        medical_document.file.path

    )

    try:

        image = Image.open(

            image_path

        )

        text = (

            pytesseract.image_to_string(

                image

            )

        )

    except Exception as e:

        text = (

            f"OCR Error: {str(e)}"

        )

    patient_name = (

        extract_patient_name(

            text

        )

    )

    hospital_name = (

        extract_hospital_name(

            text

        )

    )

    diagnosis = (

        extract_diagnosis(

            text

        )

    )

    amount = (

        extract_amount(

            text

        )

    )

    verification_score = (

        calculate_score(

            patient_name,

            hospital_name,

            diagnosis,

            amount

        )

    )

    fraud = (

        detect_fraud(

            text,

            patient_name,

            hospital_name,

            diagnosis,

            amount

        )

    )

    OCRResult.objects.update_or_create(

        document=medical_document,

        defaults={

            "extracted_text": text,

            "patient_name": patient_name,

            "hospital_name": hospital_name,

            "diagnosis": diagnosis,

            "bill_amount": amount if amount else None,

            "verification_score": verification_score,

            "is_verified": verification_score >= 75,

            "fraud_score": fraud["score"],

            "fraud_level": fraud["level"],

            "verified_by_ai": fraud["verified"],

            "fraud_reasons": fraud["reasons"],

        }

    )