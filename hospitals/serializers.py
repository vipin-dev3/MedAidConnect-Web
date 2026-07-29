from rest_framework import serializers
from django.db.models import Sum
from .models import Hospital, HospitalBankAccount, Doctor


class DoctorSerializer(serializers.ModelSerializer):
    hospital_name = serializers.CharField(source="hospital.name", read_only=True)

    class Meta:
        model = Doctor
        fields = (
            "id",
            "hospital",
            "hospital_name",
            "doctor_name",
            "registration_number",
            "department",
            "signature_image",
            "status",
            "created_at",
        )
        read_only_fields = ("id", "created_at")
        extra_kwargs = {
            'hospital': {'required': False, 'allow_null': True}
        }


class HospitalBankAccountSerializer(serializers.ModelSerializer):
    masked_account_number = serializers.CharField(read_only=True)

    class Meta:
        model = HospitalBankAccount
        fields = (
            "id",
            "account_holder_name",
            "bank_name",
            "account_number",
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
    total_received = serializers.SerializerMethodField()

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
            "total_received",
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

    def get_total_received(self, obj):
        from donations.models import EmergencyDonation
        from funds.models import FundRelease
        from pool.models import PoolAllocation
        
        direct_total = EmergencyDonation.objects.filter(
            hospital=obj, 
            status="SUCCESS"
        ).aggregate(total=Sum('amount'))['total'] or 0
        
        pool_release_total = FundRelease.objects.filter(
            hospital=obj, 
            status="SUCCESS"
        ).aggregate(total=Sum('amount'))['total'] or 0

        pool_alloc_total = PoolAllocation.objects.filter(
            hospital=obj,
            status="SUCCESS"
        ).aggregate(total=Sum('amount'))['total'] or 0
        
        return float(direct_total + pool_release_total + pool_alloc_total)
