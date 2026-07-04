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

    license_file = models.FileField(
        upload_to="hospital_licenses/",
        blank=True,
        null=True
    )

    verified = models.BooleanField(
        default=False
    )

    verification_status = models.CharField(
        max_length=20,
        choices=[
            ("PENDING", "Pending"),
            ("VERIFIED", "Verified"),
            ("REJECTED", "Rejected"),
        ],
        default="PENDING"
    )

    rejection_reason = models.TextField(
        blank=True,
        default=""
    )

    def __str__(self):
        return self.name


class HospitalBankAccount(BaseModel):

    hospital = models.OneToOneField(
        Hospital,
        on_delete=models.CASCADE,
        related_name="bank_account"
    )

    account_holder_name = models.CharField(
        max_length=255
    )

    bank_name = models.CharField(
        max_length=255
    )

    account_number = models.CharField(
        max_length=64
    )

    ifsc_code = models.CharField(
        max_length=32
    )

    upi_id = models.CharField(
        max_length=100,
        blank=True,
        default=""
    )

    verified = models.BooleanField(
        default=False
    )

    verification_status = models.CharField(
        max_length=20,
        choices=[
            ("PENDING", "Pending"),
            ("VERIFIED", "Verified"),
            ("REJECTED", "Rejected"),
        ],
        default="PENDING"
    )

    def masked_account_number(self):
        return f"****{self.account_number[-4:]}" if self.account_number else ""

    def __str__(self):
        return f"{self.hospital.name} - {self.masked_account_number()}"


class Doctor(BaseModel):
    class Status(models.TextChoices):
        PENDING = "PENDING", "Pending"
        VERIFIED = "VERIFIED", "Verified"
        REJECTED = "REJECTED", "Rejected"

    hospital = models.ForeignKey(
        Hospital,
        on_delete=models.CASCADE,
        related_name="doctors"
    )

    doctor_name = models.CharField(
        max_length=255
    )

    registration_number = models.CharField(
        max_length=100,
        unique=True
    )

    department = models.CharField(
        max_length=255
    )

    signature_image = models.ImageField(
        upload_to="signatures/"
    )

    status = models.CharField(
        max_length=20,
        choices=Status.choices,
        default=Status.VERIFIED  # Defaulting to verified as admin registers them
    )

    def __str__(self):
        return f"{self.doctor_name} ({self.registration_number})"
