from django.db import models

from core.base_models import BaseModel

from emergency.models import EmergencyRequest

from accounts.models import User
from hospitals.models import Hospital


class FundRelease(BaseModel):

    emergency = models.ForeignKey(
        EmergencyRequest,
        on_delete=models.CASCADE
    )

    hospital = models.ForeignKey(
        Hospital,
        on_delete=models.CASCADE,
        null=True,
        blank=True
    )

    amount = models.DecimalField(
        max_digits=12,
        decimal_places=2
    )

    released_by = models.ForeignKey(
        User,
        on_delete=models.SET_NULL,
        null=True
    )

    status = models.CharField(
        max_length=30,
        choices=[
            ("SUCCESS", "Success"),
            ("FAILED", "Failed"),
        ],
        default="SUCCESS"
    )

    payout_reference = models.CharField(
        max_length=255,
        blank=True,
        default=""
    )

    bank_account_snapshot = models.JSONField(
        default=dict,
        blank=True
    )

    blockchain_hash = models.CharField(
        max_length=255,
        blank=True
    )
