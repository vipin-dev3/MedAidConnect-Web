from rest_framework import serializers

from .models import Donation


class DonationSerializer(
    serializers.ModelSerializer
):

    class Meta:

        model = Donation

        fields = "__all__"


class CreateOrderSerializer(
    serializers.Serializer
):

    amount = serializers.DecimalField(

        max_digits=12,

        decimal_places=2

    )

    emergency_id = serializers.UUIDField()

class DonorStatsSerializer(serializers.Serializer):

    total_donated = serializers.DecimalField(
        max_digits=12,
        decimal_places=2,
    )

    patients_supported = serializers.IntegerField()

    hospitals_supported = serializers.IntegerField()

    successful_donations = serializers.IntegerField()

from emergency.models import EmergencyRequest


class DonationHistorySerializer(serializers.ModelSerializer):

    patient_name = serializers.CharField(
        source="emergency.patient_name",
        read_only=True,
    )

    disease = serializers.CharField(
        source="emergency.disease",
        read_only=True,
    )

    hospital = serializers.CharField(
        source="emergency.hospital.name",
        read_only=True,
    )

    class Meta:
        model = Donation

        fields = [
            "id",
            "patient_name",
            "disease",
            "hospital",
            "amount",
            "payment_status",
            "blockchain_transaction_hash",
            "created_at",
        ]


class MonthlyDonationSerializer(serializers.Serializer):

    month = serializers.CharField()

    amount = serializers.DecimalField(
        max_digits=12,
        decimal_places=2,
    )


class DonorBadgeSerializer(serializers.Serializer):

    badge = serializers.CharField()

    total_donated = serializers.DecimalField(
        max_digits=12,
        decimal_places=2,
    )