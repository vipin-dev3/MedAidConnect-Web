from django.db import models
from core.base_models import BaseModel
from accounts.models import User
from emergency.models import EmergencyRequest

class PoolDonation(BaseModel):
    donor = models.ForeignKey(User, on_delete=models.CASCADE, related_name="pool_donations")
    amount = models.DecimalField(max_digits=12, decimal_places=2)
    payment_id = models.CharField(max_length=255, blank=True, null=True)
    status = models.CharField(max_length=20, default="SUCCESS")
    blockchain_hash = models.CharField(max_length=255, blank=True, null=True)

class EmergencyDonation(BaseModel):
    donor = models.ForeignKey(User, on_delete=models.CASCADE, related_name="emergency_donations")
    emergency = models.ForeignKey(EmergencyRequest, on_delete=models.CASCADE, related_name="direct_donations")
    hospital = models.ForeignKey("hospitals.Hospital", on_delete=models.CASCADE, related_name="received_direct_donations")
    amount = models.DecimalField(max_digits=12, decimal_places=2)
    payment_id = models.CharField(max_length=255, blank=True, null=True)
    status = models.CharField(max_length=20, default="SUCCESS")
    blockchain_hash = models.CharField(max_length=255, blank=True, null=True)

class PendingDonation(BaseModel):
    class Status(models.TextChoices):
        PENDING = "PENDING", "Pending"
        SUCCESS = "SUCCESS", "Success"
        FAILED = "FAILED", "Failed"
        CANCELLED = "CANCELLED", "Cancelled"

    donor = models.ForeignKey(User, on_delete=models.CASCADE, related_name="pending_donations")
    emergency = models.ForeignKey(EmergencyRequest, on_delete=models.CASCADE, related_name="pending_donations", null=True, blank=True)
    amount = models.DecimalField(max_digits=12, decimal_places=2)
    razorpay_order_id = models.CharField(max_length=255, unique=True)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    verified = models.BooleanField(default=False)
    failure_reason = models.TextField(blank=True, null=True)
