from django.db import models
from core.base_models import BaseModel
from hospitals.models import Hospital


class EmergencyRequest(BaseModel):

    class Status(models.TextChoices):

        DRAFT = "DRAFT"

        PENDING = "PENDING"

        UNDER_REVIEW = "UNDER_REVIEW"

        APPROVED = "APPROVED"

        FUNDED = "FUNDED"

        REJECTED = "REJECTED"

        CLOSED = "CLOSED"

    hospital = models.ForeignKey(
        Hospital,
        on_delete=models.CASCADE,
        related_name="requests"
    )

    patient_name = models.CharField(
        max_length=255
    )

    disease = models.CharField(
        max_length=255
    )

    description = models.TextField(
        blank=True,
        default=""
    )

    amount_needed = models.DecimalField(
        max_digits=12,
        decimal_places=2
    )

    amount_raised = models.DecimalField(
        max_digits=12,
        decimal_places=2,
        default=0
    )

    priority = models.CharField(
        max_length=20,
        choices=[("LOW", "Low"), ("MEDIUM", "Medium"), ("HIGH", "High"), ("CRITICAL", "Critical")],
        default="MEDIUM"
    )

    status = models.CharField(
        max_length=30,
        choices=Status.choices,
        default=Status.DRAFT
    )

    # Phase 18: Recovery & Settlement
    treatment_summary = models.TextField(blank=True, default="")
    extra_expenses = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    is_settled = models.BooleanField(default=False)

    def __str__(self):
        return self.patient_name