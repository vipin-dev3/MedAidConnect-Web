from django.db import models

from core.base_models import BaseModel

from accounts.models import User


class AuditLog(BaseModel):

    actor = models.ForeignKey(
        User,
        on_delete=models.SET_NULL,
        null=True
    )

    action = models.CharField(
        max_length=255
    )

    entity_type = models.CharField(
        max_length=255
    )

    entity_id = models.UUIDField()

    details = models.JSONField(
        default=dict
    )
