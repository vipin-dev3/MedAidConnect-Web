from rest_framework import serializers
from .models import OCRResult

class OCRResultSummarySerializer(serializers.ModelSerializer):
    class Meta:
        model = OCRResult
        fields = ("is_verified", "verification_score", "fraud_level", "fraud_score")

class OCRResultSerializer(serializers.ModelSerializer):
    class Meta:
        model = OCRResult
        fields = "__all__"
