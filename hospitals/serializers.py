from rest_framework import serializers

from .models import Hospital, HospitalBankAccount


class HospitalBankAccountSerializer(serializers.ModelSerializer):
    masked_account_number = serializers.CharField(read_only=True)

    class Meta:
        model = HospitalBankAccount
        fields = (
            "id",
            "account_holder_name",
            "bank_name",
            "masked_account_number",
            "ifsc_code",
            "upi_id",
            "verified",
            "verification_status",
        )
        read_only_fields = (
            "id",
            "masked_account_number",
            "verified",
            "verification_status",
        )


class HospitalSerializer(
    serializers.ModelSerializer
):
    bank_account = HospitalBankAccountSerializer(read_only=True)

    class Meta:

        model = Hospital

        fields = (
            "id",
            "user",
            "name",
            "registration_number",
            "address",
            "contact_email",
            "contact_phone",
            "license_file",
            "verified",
            "verification_status",
            "rejection_reason",
            "bank_account",
            "created_at",
            "updated_at",
        )
        read_only_fields = (
            "id",
            "verified",
            "verification_status",
            "rejection_reason",
            "created_at",
            "updated_at",
        )
