from rest_framework import serializers

from .models import (
    EmergencyRequest,
    EmergencyVerification
)
from documents.serializers import MedicalDocumentSerializer
from hospitals.serializers import DoctorSerializer


class EmergencyVerificationSerializer(serializers.ModelSerializer):
    doctor_details = DoctorSerializer(source="doctor", read_only=True)

    class Meta:
        model = EmergencyVerification
        fields = "__all__"


class EmergencyRequestSerializer(
    serializers.ModelSerializer
):
    documents = MedicalDocumentSerializer(many=True, read_only=True)
    hospital_name = serializers.CharField(source="hospital.name", read_only=True)
    progress_percentage = serializers.SerializerMethodField()
    verification_record = EmergencyVerificationSerializer(read_only=True)
    doctor_name = serializers.CharField(source="doctor.doctor_name", read_only=True)

    class Meta:

        model = EmergencyRequest

        fields = "__all__"
        read_only_fields = (
            "hospital",
            "status",
            "amount_raised",
            "amount_released",
            "ai_verified",
            "verification_score",
            "fraud_score",
            "fraud_level",
            "fraud_summary",
            "review_required",
            "reviewed_by",
            "reviewed_at",
            "rejection_reason",
            "funded_at",
        )

    def get_progress_percentage(self, obj):
        if not obj.amount_needed:
            return 0
        return round(min((obj.amount_raised / obj.amount_needed) * 100, 100), 2)
