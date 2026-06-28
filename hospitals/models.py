from django.db import models
from core.base_models import BaseModel
from accounts.models import User


class Hospital(BaseModel):

    user = models.OneToOneField(
        User,
        on_delete=models.CASCADE,
        related_name="hospital"
    )

    name = models.CharField(
        max_length=255
    )

    registration_number = models.CharField(
        max_length=100,
        unique=True
    )

    address = models.TextField()

    contact_email = models.EmailField()

    contact_phone = models.CharField(
        max_length=20
    )

    verified = models.BooleanField(
        default=False
    )

    def __str__(self):
        return self.name