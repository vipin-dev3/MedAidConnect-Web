from rest_framework import serializers

from .models import MedicalDocument
from ocr.serializers import OCRResultSummarySerializer


class MedicalDocumentSerializer(
    serializers.ModelSerializer
):

    file = serializers.FileField()
    ocr_result = OCRResultSummarySerializer(read_only=True)

    class Meta:

        model = MedicalDocument

        fields = (
            "id",
            "document_type",
            "file",
            "ipfs_cid",
            "blockchain_hash",
            "emergency_request",
            "ocr_result",
            "uploaded_at",
            "created_at",
            "updated_at",
        )

        read_only_fields = (
            "id",
            "uploaded_at",
            "created_at",
            "updated_at",
        )
