from django.db import models

from core.base_models import BaseModel

from emergency.models import EmergencyRequest


class MedicalDocument(BaseModel):

    DOCUMENT_TYPES = [

        ("MEDICAL_REPORT", "Medical Report"),

        ("DOCTOR_SIGNATURE", "Doctor Signature"),

        ("BILL", "Bill"),

        ("COMBINED_DOCUMENT", "Combined Document (Report+Sign+Bill)"),

        ("SUPPORTING_DOCUMENT", "Supporting Document"),
    ]

    emergency_request = models.ForeignKey(
        EmergencyRequest,
        on_delete=models.CASCADE,
        related_name="documents"
    )

    document_type = models.CharField(
        max_length=50,
        choices=DOCUMENT_TYPES
    )

    file = models.FileField(
        upload_to="medical_documents/"
    )

    ipfs_cid = models.CharField(
        max_length=100,
        blank=True,
        null=True
    )

    blockchain_hash = models.CharField(
        max_length=255,
        blank=True,
        null=True
    )

    uploaded_at = models.DateTimeField(
        auto_now_add=True
    )

    def __str__(self):

        return self.document_type
