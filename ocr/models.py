from django.db import models

from core.base_models import BaseModel

from documents.models import MedicalDocument


class OCRResult(BaseModel):

    document = models.OneToOneField(
        MedicalDocument,
        on_delete=models.CASCADE,
        related_name="ocr_result"
    )

    extracted_text = models.TextField()

    patient_name = models.CharField(
        max_length=255,
        blank=True
    )

    hospital_name = models.CharField(
        max_length=255,
        blank=True
    )

    doctor_name = models.CharField(
        max_length=255,
        blank=True
    )

    registration_number = models.CharField(
        max_length=100,
        blank=True
    )

    admission_date = models.CharField( # Storing as CharField for flexibility if date extraction fails
        max_length=50,
        blank=True
    )

    discharge_date = models.CharField(
        max_length=50,
        blank=True
    )

    diagnosis = models.TextField(
        blank=True
    )

    bill_amount = models.DecimalField(
        max_digits=12,
        decimal_places=2,
        null=True,
        blank=True
    )

    report_date = models.DateField(
        null=True,
        blank=True
    )

    verification_score = models.IntegerField(
        default=0
    )

    is_verified = models.BooleanField(
        default=False
    )

    # NEW

    fraud_score = models.IntegerField(
        default=0
    )

    fraud_level = models.CharField(
        max_length=20,
        default="LOW"
    )

    verified_by_ai = models.BooleanField(
        default=False
    )

    fraud_reasons = models.JSONField(
        default=list
    )

    # Phase 17: Advanced Flags
    is_duplicate = models.BooleanField(default=False)
    ocr_form_mismatch = models.BooleanField(default=False)
    hospital_trust_score = models.IntegerField(default=100)
    doctor_verified = models.BooleanField(default=False)
    signature_detected = models.BooleanField(default=False)
    signatory_verified = models.BooleanField(default=False)
    blockchain_hash = models.CharField(max_length=255, blank=True, null=True)
    file_hash = models.CharField(max_length=64, blank=True)

    def __str__(self):

        return str(
            self.document.id
        )
