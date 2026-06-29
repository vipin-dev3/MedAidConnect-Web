from django.db import models

from core.base_models import BaseModel

from accounts.models import User

from emergency.models import EmergencyRequest


class Donation(BaseModel):

    class PaymentStatus(models.TextChoices):

        PENDING = "PENDING"

        SUCCESS = "SUCCESS"

        FAILED = "FAILED"

        REFUNDED = "REFUNDED"

    donor = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name="donations"
    )

    emergency = models.ForeignKey(
        EmergencyRequest,
        on_delete=models.CASCADE,
        related_name="donations"
    )

    amount = models.DecimalField(
        max_digits=12,
        decimal_places=2
    )

    payment_status = models.CharField(
        max_length=20,
        choices=PaymentStatus.choices,
        default=PaymentStatus.PENDING
    )

    transaction_id = models.CharField(
        max_length=255,
        blank=True,
        null=True
    )

    payment_gateway = models.CharField(
        max_length=100,
        blank=True,
        null=True
    )

    razorpay_order_id = models.CharField(
        max_length=255,
        blank=True,
        null=True
    )

    razorpay_payment_id = models.CharField(
        max_length=255,
        blank=True,
        null=True
    )

    razorpay_signature = models.CharField(
        max_length=500,
        blank=True,
        null=True
    )

    blockchain_transaction_hash = models.CharField(
        max_length=255,
        blank=True,
        null=True
    )

    added_to_pool = models.BooleanField(
        default=False
    )

class PendingDonation(BaseModel):

    donor = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name="pending_donations"
    )

    emergency = models.ForeignKey(
        EmergencyRequest,
        on_delete=models.CASCADE,
        related_name="pending_donations"
    )

    amount = models.DecimalField(
        max_digits=12,
        decimal_places=2
    )

    razorpay_order_id = models.CharField(
        max_length=255,
        unique=True
    )

    verified = models.BooleanField(
        default=False
    )

    def __str__(self):
        return f"{self.donor.username} - {self.razorpay_order_id}"

    def __str__(self):

        return (
            f"{self.donor.username}"
            f" - ₹{self.amount}"
        )