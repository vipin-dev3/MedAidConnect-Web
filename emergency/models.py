from django.db import models
from core.base_models import BaseModel
from hospitals.models import Hospital, Doctor
from accounts.models import User

class EmergencyRequest(BaseModel):
    class Status(models.TextChoices):
        DRAFT = "DRAFT"
        PENDING = "PENDING"
        OCR_PROCESSING = "OCR_PROCESSING"
        UNDER_REVIEW = "UNDER_REVIEW"
        APPROVED = "APPROVED"
        FUNDED = "FUNDED"
        REJECTED = "REJECTED"
        CLOSED = "CLOSED"

    hospital = models.ForeignKey(Hospital, on_delete=models.CASCADE, related_name="requests")
    patient_name = models.CharField(max_length=255)
    disease = models.CharField(max_length=255)
    description = models.TextField(blank=True, default="")
    amount_needed = models.DecimalField(max_digits=12, decimal_places=2)
    amount_raised = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    amount_released = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    amount_direct = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    amount_pool = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    priority = models.CharField(max_length=20, choices=[("LOW", "Low"), ("MEDIUM", "Medium"), ("HIGH", "High"), ("CRITICAL", "Critical")], default="MEDIUM")
    status = models.CharField(max_length=30, choices=Status.choices, default=Status.DRAFT)
    ai_verified = models.BooleanField(default=False)
    verification_score = models.IntegerField(default=0)
    fraud_score = models.IntegerField(default=0)
    fraud_level = models.CharField(max_length=20, default="LOW")
    fraud_summary = models.JSONField(default=list)
    review_required = models.BooleanField(default=False)
    reviewed_by = models.ForeignKey(User, on_delete=models.SET_NULL, null=True, blank=True, related_name="reviewed_emergencies")
    reviewed_at = models.DateTimeField(null=True, blank=True)
    rejection_reason = models.TextField(blank=True, default="")
    funded_at = models.DateTimeField(null=True, blank=True)
    treatment_summary = models.TextField(blank=True, default="")
    thank_you_note = models.TextField(blank=True, default="")
    recovery_image = models.ImageField(upload_to="recovery_stories/", null=True, blank=True)
    extra_expenses = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    is_settled = models.BooleanField(default=False)

    # Step 8: Verification Database
    doctor = models.ForeignKey(
        Doctor, 
        on_delete=models.SET_NULL, 
        null=True, 
        blank=True, 
        related_name="emergency_requests"
    )

    def __str__(self):
        return self.patient_name

class EmergencyVerification(BaseModel):
    class Status(models.TextChoices):
        VERIFIED = "VERIFIED", "Verified"
        REJECTED = "REJECTED", "Rejected"
        PENDING = "PENDING", "Pending"

    emergency = models.OneToOneField(
        EmergencyRequest,
        on_delete=models.CASCADE,
        related_name="verification_record"
    )

    doctor = models.ForeignKey(
        Doctor,
        on_delete=models.SET_NULL,
        null=True,
        related_name="verifications"
    )

    ocr_score = models.IntegerField(default=0)
    signature_score = models.IntegerField(default=0)
    overall_score = models.IntegerField(default=0)
    verification_status = models.CharField(
        max_length=20,
        choices=Status.choices,
        default=Status.PENDING
    )

    metadata = models.JSONField(default=dict) # To store matched/missing fields

    def __str__(self):
        return f"Verification for {self.emergency.patient_name}"
