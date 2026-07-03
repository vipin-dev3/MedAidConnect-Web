from rest_framework import serializers
from .models import PoolDonation, EmergencyDonation

class PoolDonationSerializer(serializers.ModelSerializer):
    donor_name = serializers.CharField(source="donor.username", read_only=True)
    class Meta:
        model = PoolDonation
        fields = "__all__"

class EmergencyDonationSerializer(serializers.ModelSerializer):
    donor_name = serializers.CharField(source="donor.username", read_only=True)
    patient_name = serializers.CharField(source="emergency.patient_name", read_only=True)
    hospital_name = serializers.CharField(source="hospital.name", read_only=True)
    class Meta:
        model = EmergencyDonation
        fields = "__all__"

class CreateOrderSerializer(serializers.Serializer):
    amount = serializers.DecimalField(max_digits=12, decimal_places=2)
    emergency_id = serializers.UUIDField(required=False, allow_null=True)
