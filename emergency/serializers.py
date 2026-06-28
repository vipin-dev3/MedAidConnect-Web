from rest_framework import serializers

from .models import (
    EmergencyRequest
)
from documents.serializers import MedicalDocumentSerializer


class EmergencyRequestSerializer(
    serializers.ModelSerializer
):
    documents = MedicalDocumentSerializer(many=True, read_only=True)

    class Meta:

        model = EmergencyRequest

        fields = "__all__"
        read_only_fields = ("hospital",)
