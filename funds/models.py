from django.db import models

from core.base_models import BaseModel

from emergency.models import EmergencyRequest

from accounts.models import User


class FundRelease(BaseModel):

    emergency = models.ForeignKey(
        EmergencyRequest,
        on_delete=models.CASCADE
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

    blockchain_hash = models.CharField(
        max_length=255,
        blank=True
    )