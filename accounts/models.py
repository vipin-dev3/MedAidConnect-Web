from django.contrib.auth.models import AbstractUser
from django.db import models
import uuid


class User(AbstractUser):

    class Role(models.TextChoices):

        DONOR = "DONOR", "Donor"

        HOSPITAL_ADMIN = (
            "HOSPITAL_ADMIN",
            "Hospital Admin"
        )

        REVIEW_ADMIN = (
            "REVIEW_ADMIN",
            "Review Admin"
        )

        SUPER_ADMIN = (
            "SUPER_ADMIN",
            "Super Admin"
        )

    id = models.UUIDField(
        primary_key=True,
        default=uuid.uuid4,
        editable=False
    )

    phone = models.CharField(
        max_length=20,
        blank=True,
        null=True
    )

    role = models.CharField(
        max_length=30,
        choices=Role.choices,
        default=Role.DONOR
    )

    is_verified = models.BooleanField(
        default=False
    )

    created_at = models.DateTimeField(
        auto_now_add=True
    )

    updated_at = models.DateTimeField(
        auto_now=True
    )

    def __str__(self):
        return self.username
